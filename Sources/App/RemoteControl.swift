import AppKit

/// Команды бота. Название после «/» совпадает с rawValue.
enum RemoteCommand: String, CaseIterable {
    case status
    case lowPowerOn = "lowpower_on"
    case lowPowerOff = "lowpower_off"
    case limit, lock
    case screenOff = "screen_off"
    case screenOn = "screen_on"
    case shutdown, help

    private var symbol: String {
        switch self {
        case .status: return "📊"
        case .lowPowerOn: return "🍃"
        case .lowPowerOff: return "⚡️"
        case .limit: return "🔋"
        case .lock: return "🔒"
        case .screenOff: return "🌙"
        case .screenOn: return "☀️"
        case .shutdown: return "⛔️"
        case .help: return "❓"
        }
    }

    /// Надпись на кнопке под полем ввода. Нажатие присылает её боту как обычное сообщение.
    func button(_ r: RemoteStrings) -> String { symbol + " " + r.title(self) }

    /// Кнопка могла остаться от прежнего языка, поэтому подходят надписи на всех языках.
    static func parse(_ text: String) -> RemoteCommand? {
        let text = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if text.hasPrefix("/") {
            let word = text.dropFirst().prefix { !$0.isWhitespace && $0 != "@" }.lowercased()
            return word == "start" ? .help : RemoteCommand(rawValue: word)
        }
        return allCases.first { command in Language.allCases.contains { command.button($0.remote) == text } }
    }
}

/// Управление этим Mac через бота Telegram. Выключено, пока его не включат в настройках.
///
/// Команды принимаются только из чата, который подключил сам пользователь. Пока Mac спит, Telegram хранит
/// сообщения до суток, поэтому запоздавшие команды не выполняются. Работает только в главном потоке.
final class RemoteControl: ObservableObject {
    @Published var enabled = UserDefaults.standard.bool(forKey: "telegramControl") {
        didSet {
            guard enabled != oldValue else { return }
            UserDefaults.standard.set(enabled, forKey: "telegramControl")
            skipsWaiting = enabled
            greets = enabled
            restart()
        }
    }
    @Published var stayAwake = UserDefaults.standard.bool(forKey: "telegramStayAwake") {
        didSet {
            UserDefaults.standard.set(stayAwake, forKey: "telegramStayAwake")
            tick()
        }
    }
    @Published private(set) var problem: String?

    var isRunning: Bool { access != nil }

    private static let commandAge: TimeInterval = 120       // команды старше не выполняются
    private static let countdown: TimeInterval = 30         // время на отмену выключения
    private static let awakeAfterScreenOff: TimeInterval = 3600

    private weak var model: Model?
    private let history = MacHistory()
    private let awake = StayAwake()
    private var activity: NSObjectProtocol?

    private var access: TelegramLink.Access?    // бот, с которым идёт работа
    private var polling: Task<Void, Never>?
    private var offset: Int64 = 0
    private var lastAnswer = Date.distantPast   // когда Telegram в последний раз ответил на запрос команд
    private var skipsWaiting = false            // не выполнять то, что написали боту до включения управления
    private var greets = false
    private var menuSent: String?
    private var awakeUntil: Date?

    private enum Shutdown {
        case none
        case asked(code: String, until: Date)
        case counting(code: String, message: Int64)
        case closing
        case blocked(code: String, until: Date)
    }
    private var shutdown = Shutdown.none
    private var quitReply: ((Bool) -> Void)?
    private var eventResult: Result<Void, Error>?       // передана ли macOS просьба выключить Mac

    private var language: Language { model?.language ?? .saved }
    private var r: RemoteStrings { language.remote }
    private var s: Strings { language.strings }

    // MARK: запуск и остановка

    func attach(to model: Model) {
        self.model = model
        guard Demo.current == nil else { return }
        model.telegram.onAccess = { [weak self] in self?.restart() }
        history.onDisplayWake = { [weak self] in self?.awakeUntil = nil }
        // Соединение, открытое до сна, может ещё долго ждать ответа, поэтому после сна запрос начинается заново.
        NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didWakeNotification, object: nil, queue: .main) { [weak self] _ in self?.restart() }
        if model.config.shutdown != nil { model.config.shutdown = nil }
    }

    private func restart() {
        polling?.cancel()
        polling = nil
        problem = nil
        let next = model?.telegram.access
        if next != access { offset = 0 }

        let old = access
        access = enabled ? next : nil
        if let old, access == nil {
            sayGoodbye(old)
            // После отключения бота управление для следующего нужно включить заново. Остановку закончит didSet.
            if enabled {
                enabled = false
                return
            }
        }
        guard let access else {
            shutdown = .none
            menuSent = nil
            awakeUntil = nil
            if let activity { ProcessInfo.processInfo.endActivity(activity) }
            activity = nil
            tick()
            return
        }
        // Без этого macOS может замедлить программу, у которой нет окон, и команды пришли бы с опозданием.
        if activity == nil {
            activity = ProcessInfo.processInfo.beginActivity(options: .userInitiatedAllowingIdleSystemSleep,
                                                             reason: "Telegram")
        }
        history.start()
        polling = Task { @MainActor [weak self] in await self?.poll(access) }
        tick()
    }

    /// Вызывается каждые 5 секунд и после изменения настроек.
    func tick() {
        guard let model, Demo.current == nil else { return }
        if let battery = model.battery { history.note(onAC: battery.onAC) }
        let plugged = model.battery?.pluggedIn ?? true      // у Mac без батареи есть только сеть
        if let until = awakeUntil, until < Date() { awakeUntil = nil }
        awake.on = access != nil && (stayAwake && plugged || awakeUntil != nil || isShuttingDown)
    }

    @MainActor
    private func poll(_ access: TelegramLink.Access) async {
        var failures = 0
        while !Task.isCancelled {
            do {
                if skipsWaiting {
                    // Отрицательный сдвиг отдаёт только последнее сообщение и забывает прежние.
                    let waiting = try await Telegram.commands(token: access.token, offset: -1, wait: 0)
                    try Task.checkCancellation()
                    if let last = waiting.updates.last { offset = last.update_id + 1 }
                    skipsWaiting = false
                    lastAnswer = Date()
                }
                if greets {
                    greets = false
                    say(r.welcome)
                }
                // После перерыва сначала забираем то, что накопилось: возраст нажатий в нём неизвестен.
                let wasAway = Date().timeIntervalSince(lastAnswer) >= Self.commandAge
                let answer = try await Telegram.commands(token: access.token, offset: offset, wait: wasAway ? 0 : 25)
                try Task.checkCancellation()
                failures = 0
                if problem != nil { problem = nil }
                // Нажатая кнопка пришла бы с прошлым ответом, если бы её нажали раньше него.
                let isRecent = Date().timeIntervalSince(lastAnswer) < Self.commandAge
                lastAnswer = Date()
                if let last = answer.updates.last { offset = last.update_id + 1 }
                sendMenu()
                receive(answer.updates, now: answer.now, pressesAreRecent: isRecent, from: access.chat)
            } catch {
                if Task.isCancelled { return }
                failures += 1
                if failures >= 3 {
                    let isTaken = (error as? Telegram.Failure)?.code == 409
                    problem = isTaken ? r.botIsTaken : error.localizedDescription
                }
                try? await Task.sleep(nanoseconds: UInt64(min(60, 5 * failures)) * 1_000_000_000)
            }
        }
    }

    // MARK: разбор команд

    @MainActor
    private func receive(_ updates: [Telegram.Update], now: Date, pressesAreRecent: Bool, from chat: Int64) {
        var missed: [String] = []
        for update in updates {
            if let message = update.message {
                guard message.chat.id == chat, message.chat.type == "private", let text = message.text else { continue }
                let command = RemoteCommand.parse(text)
                if now.timeIntervalSince1970 - Double(message.date) > Self.commandAge {
                    if let command, command != .help { missed.append(r.title(command)) }
                } else {
                    perform(command ?? .help)
                }
            } else if let press = update.callback_query, press.from.id == chat, press.message?.chat.id == chat {
                handle(press, isRecent: pressesAreRecent)
            }
        }
        if !missed.isEmpty { say(r.missed(missed.joined(separator: ", "))) }
    }

    @MainActor
    private func perform(_ command: RemoteCommand) {
        guard let model else { return }
        switch command {
        case .help:
            say(r.welcome)
        case .status:
            Task { @MainActor in await sendStatus() }
        case .lowPowerOn, .lowPowerOff:
            Task { @MainActor in await setLowPower(command == .lowPowerOn) }
        case .limit:
            let now = model.config.fullActive ? r.fullActive : model.config.target < 100 ? s.limitIs(model.config.limit) : s.limitOff
            let limits = [60, 70, 80, 85, 90, 100].map { Self.key("\($0)%", "limit:\($0)") }
            say(now + ".\n" + r.limitAsk, keys: [Array(limits.prefix(3)), Array(limits.suffix(3)), [Self.key(r.fullOnce, "full")]])
        case .lock:
            Task { @MainActor in say(await MacControl.lock() ? r.locked : r.lockFailed) }
        case .screenOff:
            Task { @MainActor in await turnScreenOff() }
        case .screenOn:
            Task { @MainActor in await turnScreenOn() }
        case .shutdown:
            askAboutShutdown()
        }
    }

    @MainActor
    private func handle(_ press: Telegram.Update.Press, isRecent: Bool) {
        let words = (press.data ?? "").split(separator: ":").map(String.init)
        let action = words.first ?? "", value = words.count > 1 ? words[1] : ""
        guard let model, let message = press.message?.message_id else { return }
        var isKnown = isRecent
        if isRecent {
            switch action {
            case "limit":
                guard let limit = Int(value), (50...100).contains(limit) else { return }
                model.setLimit(limit)
                edit(message, limit < 100 ? r.limitSet(limit) : s.limitOff, serviceNeeded: true)
            case "full" where model.config.target >= 100 && !model.config.fullActive:
                edit(message, s.limitOff, serviceNeeded: true)      // и так зарядится до 100%
            case "full":
                var config = model.config
                config.full = Date().timeIntervalSince1970
                model.config = config
                edit(message, model.battery?.pluggedIn == false ? r.fullWaiting : r.fullStarted, serviceNeeded: true)
            case "down":
                isKnown = startCountdown(value, message)
            case "cancel":
                isKnown = cancelShutdown(value, message)
            case "force":
                isKnown = forceShutdown(value, message)
            default:
                isKnown = false
            }
        }
        // Без ответа кнопка в Telegram продолжала бы крутиться.
        call("answerCallbackQuery", ["callback_query_id": press.id, "text": isKnown ? "" : r.pressAgain])
    }

    // MARK: действия

    @MainActor
    private func setLowPower(_ on: Bool) async {
        guard let model else { return }
        if ProcessInfo.processInfo.isLowPowerModeEnabled != on {
            guard model.serviceAlive else { return say(s.lowPowerFailed + " " + s.helperSilent) }
            model.setLowPower(on)
            // Служба проверяет просьбы раз в 5 секунд.
            for _ in 0..<24 where ProcessInfo.processInfo.isLowPowerModeEnabled != on {
                try? await Task.sleep(nanoseconds: 500_000_000)
            }
        }
        let isOn = ProcessInfo.processInfo.isLowPowerModeEnabled
        say(isOn != on ? s.lowPowerFailed : isOn ? r.lowPowerIsOn : r.lowPowerIsOff)
    }

    @MainActor
    private func turnScreenOff() async {
        // Сначала запрет сна: от батареи Mac может уснуть сразу за экраном.
        awakeUntil = Date().addingTimeInterval(Self.awakeAfterScreenOff)
        tick()
        var isOff = await MacControl.displayOff()
        if !isOff {
            // Состояние экрана macOS сообщает не на всех Mac, а в журнал питания записывает.
            await history.readLog()
            isOff = !history.display.on
        }
        if isOff {
            say(r.screenIsOff)
        } else {
            awakeUntil = nil
            tick()
            say(r.screenOffFailed)
        }
    }

    @MainActor
    private func turnScreenOn() async {
        let isOn = await MacControl.displayOn()
        awakeUntil = nil
        tick()
        say(isOn ? r.screenIsOn : MacInfo.lidClosed ? r.lidIsClosed : r.screenOnFailed)
        if isOn, !history.display.on { await history.readLog() }
    }

    // MARK: выключение

    var isShuttingDown: Bool {
        switch shutdown {
        case .counting, .closing: return true
        case .none, .asked, .blocked: return false
        }
    }

    @MainActor
    private func askAboutShutdown() {
        guard !isShuttingDown else { return say(r.shutdownRuns) }
        let code = Self.code()
        shutdown = .asked(code: code, until: Date().addingTimeInterval(Self.commandAge))
        say(r.shutdownAsk(MacInfo.name), keys: [[Self.key(r.shutdownYes, "down:" + code), Self.key(s.cancel, "cancel:" + code)]])
    }

    @MainActor
    private func startCountdown(_ code: String, _ message: Int64) -> Bool {
        guard case .asked(code, let until) = shutdown, Date() < until else { return false }
        shutdown = .counting(code: code, message: message)
        tick()
        edit(message, r.shutdownSoon(Int(Self.countdown)), keys: [[Self.key(s.cancel, "cancel:" + code)]])
        let end = Date().addingTimeInterval(Self.countdown)
        Task { @MainActor in
            while Date() < end {
                try? await Task.sleep(nanoseconds: 500_000_000)
                guard case .counting(code, _) = shutdown else { return }    // отменили
            }
            // Если во время отсчёта закрыли крышку, Mac досчитал бы только после пробуждения.
            guard Date().timeIntervalSince(end) < 30 else {
                shutdown = .none
                return edit(message, r.shutdownSlept)
            }
            await shutDown(message)
        }
        return true
    }

    @MainActor
    private func cancelShutdown(_ code: String, _ message: Int64) -> Bool {
        switch shutdown {
        case .asked(code, _), .counting(code, _), .blocked(code, _):
            shutdown = .none
            tick()
            edit(message, r.shutdownCancelled)
            return true
        default:
            return false
        }
    }

    @MainActor
    private func shutDown(_ message: Int64) async {
        shutdown = .closing
        edit(message, r.shutdownNow)
        try? await Task.sleep(nanoseconds: 1_000_000_000)   // сообщение должно уйти раньше, чем закроется сеть
        eventResult = nil
        Task { @MainActor in
            do { eventResult = .success(try await MacControl.shutDown()) } catch { eventResult = .failure(error) }
        }

        // macOS просит программы закрыться и ждёт каждую до 45 секунд.
        let started = Date()
        while true {
            try? await Task.sleep(nanoseconds: 500_000_000)
            let elapsed = Date().timeIntervalSince(started)
            if case .failure(let error) = eventResult { return offerForce(r.shutdownDenied + "\n" + error.localizedDescription) }
            // Просьба не ушла: скорее всего, macOS ждёт на экране ответа, разрешить ли её.
            if eventResult == nil, elapsed > 20 { return offerForce(r.shutdownDenied) }
            let others = Self.otherPrograms()
            if let reply = quitReply {
                if others.isEmpty { return reply(true) }
                if elapsed > 35 {
                    quitReply = nil
                    reply(false)
                    return offerForce(r.shutdownBlocked(others.joined(separator: ", ")))
                }
            } else if elapsed > 60 {
                return offerForce(others.isEmpty ? r.shutdownFailed : r.shutdownBlocked(others.joined(separator: ", ")))
            }
        }
    }

    /// Нужно ли FishCharge подождать с выходом. Ответ придёт позже, через reply.
    func delaysQuit(_ reply: @escaping (Bool) -> Void) -> Bool {
        guard case .closing = shutdown, !Self.otherPrograms().isEmpty else { return false }
        quitReply = reply
        return true
    }

    private static func otherPrograms() -> [String] {
        NSWorkspace.shared.runningApplications.filter {
            $0.activationPolicy == .regular && !$0.isTerminated && $0.bundleIdentifier != "com.apple.finder"
                && $0 != NSRunningApplication.current
        }.compactMap(\.localizedName)
    }

    @MainActor
    private func offerForce(_ reason: String) {
        guard model?.serviceAlive == true else {
            shutdown = .none
            tick()
            return say(reason)
        }
        let code = Self.code()
        shutdown = .blocked(code: code, until: Date().addingTimeInterval(600))
        tick()
        say(reason + "\n\n" + r.forceAsk, keys: [[Self.key(r.forceYes, "force:" + code)], [Self.key(r.forceNo, "cancel:" + code)]])
    }

    @MainActor
    private func forceShutdown(_ code: String, _ message: Int64) -> Bool {
        guard case .blocked(code, let until) = shutdown, Date() < until, let model else { return false }
        shutdown = .closing
        edit(message, r.shutdownNow)
        model.config.shutdown = Date().timeIntervalSince1970
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 40_000_000_000)
            model.config.shutdown = nil
            shutdown = .none
            tick()
            say(r.shutdownFailed)
        }
        return true
    }

    // MARK: состояние

    @MainActor
    private func sendStatus() async {
        guard let model, let access else { return }
        call("sendChatAction", ["chat_id": access.chat, "action": "typing"])
        model.refresh()
        tick()
        async let load = Task.detached { MacInfo.load() }.value
        if !history.isExact { await history.readLog() }
        say(StatusReport(model: model, history: history, load: await load).text)
    }

    // MARK: сообщения

    private static func code() -> String { String(UUID().uuidString.prefix(8)) }

    private static func key(_ title: String, _ data: String) -> [String: String] {
        ["text": title, "callback_data": data]
    }

    /// Кнопки под полем ввода.
    private var keyboard: [String: Any] {
        let rows: [[RemoteCommand]] = [[.status], [.lowPowerOn, .lowPowerOff], [.limit, .lock], [.screenOff, .screenOn], [.shutdown]]
        return ["keyboard": rows.map { $0.map { ["text": $0.button(r)] } }, "resize_keyboard": true, "is_persistent": true]
    }

    private func say(_ text: String, keys: [[[String: String]]]? = nil) {
        guard let access else { return }
        let markup: [String: Any] = keys.map { ["inline_keyboard": $0] } ?? keyboard
        Task {
            for attempt in 0..<3 {
                if (try? await Telegram.send(text, token: access.token, chat: access.chat, markup: markup)) != nil { return }
                if attempt < 2 { try? await Task.sleep(nanoseconds: 3_000_000_000) }
            }
        }
    }

    /// Меняет сообщение с кнопками на ответ, чтобы их нельзя было нажать ещё раз.
    private func edit(_ message: Int64, _ text: String, keys: [[[String: String]]] = [], serviceNeeded: Bool = false) {
        guard let access else { return }
        let warning = serviceNeeded && model?.serviceAlive != true ? "\n" + s.helperSilent : ""
        call("editMessageText", ["chat_id": access.chat, "message_id": message, "text": text + warning,
                                 "reply_markup": ["inline_keyboard": keys]])
    }

    private func call(_ method: String, _ body: [String: Any]) {
        guard let access else { return }
        Task { try? await Telegram.perform(method, token: access.token, body) }
    }

    /// Список команд в меню бота. Видит его только этот чат.
    private func sendMenu() {
        guard let access, menuSent != language.rawValue else { return }
        menuSent = language.rawValue
        let commands = RemoteCommand.allCases.map { ["command": $0.rawValue, "description": r.title($0)] }
        call("setMyCommands", ["commands": commands, "scope": ["type": "chat", "chat_id": access.chat]])
    }

    private func sayGoodbye(_ old: TelegramLink.Access) {
        let text = r.stopped
        Task {
            try? await Telegram.perform("deleteMyCommands", token: old.token, ["scope": ["type": "chat", "chat_id": old.chat]])
            _ = try? await Telegram.send(text, token: old.token, chat: old.chat, markup: ["remove_keyboard": true])
        }
    }
}

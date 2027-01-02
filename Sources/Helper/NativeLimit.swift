import Foundation
import notify

// Встроенный лимит зарядки macOS 26.4 и новее, от 80 до 100%.
//
// Новые прошивки закрыли программам ключи SMC, которые останавливали зарядку. Остался ключ адаптера,
// но он переводит Mac на батарею. Встроенный лимит ставит сама macOS: Mac остаётся на питании от сети,
// и лимит действует даже во сне. Им управляет агент PowerUIAgent через закрытый класс PowerUISmartChargeClient.

/// Управление встроенным лимитом. Отдельный протокол нужен, чтобы проверять логику без батареи.
protocol LimitAgent {
    var isSupported: Bool { get }
    /// Лимит и его состояние: 0 выключен, 1 включён, другое число значит временную отмену самой macOS.
    func read() -> (limit: Int, state: Int)?
    func set(_ limit: Int) -> Bool
    /// Запасной путь для Mac, где set отвечает успехом, но лимит не меняет.
    func setThroughPreferences(_ limit: Int) -> Bool
    func disable() -> Bool
}

final class PowerUIAgent: LimitAgent {
    private typealias ErrorPointer = AutoreleasingUnsafeMutablePointer<NSError?>?
    private typealias Flag = @convention(c) (AnyObject, Selector) -> Bool
    private typealias ReadLimit = @convention(c) (AnyObject, Selector, ErrorPointer) -> UInt8
    private typealias ReadState = @convention(c) (AnyObject, Selector, ErrorPointer) -> UInt64
    private typealias SetLimit = @convention(c) (AnyObject, Selector, UInt8, ErrorPointer) -> Bool
    private typealias Act = @convention(c) (AnyObject, Selector, ErrorPointer) -> Bool
    private typealias Create = @convention(c) (AnyObject, Selector, NSString) -> Unmanaged<AnyObject>?

    private let client: NSObject

    /// nil, если в этой версии macOS нет нужного класса или его методы выглядят иначе.
    init?() {
        let methods = ["initWithClientName:": "@24@0:8@16", "isMCLSupported": "B16@0:8", "getMCLLimitWithError:": "C24@0:8^@16",
                       "isMCLCurrentlyEnabled:": "Q24@0:8^@16", "setMCLLimit:error:": "B28@0:8C16^@20", "disableMCL:": "B24@0:8^@16"]
        guard dlopen("/System/Library/PrivateFrameworks/PowerUI.framework/PowerUI", RTLD_NOW) != nil,
              let type = NSClassFromString("PowerUISmartChargeClient") as? NSObject.Type else { return nil }
        for (name, encoding) in methods {
            guard let method = class_getInstanceMethod(type, NSSelectorFromString(name)),
                  let found = method_getTypeEncoding(method), String(cString: found) == encoding else { return nil }
        }
        // init без имени у класса не предусмотрен, поэтому alloc и initWithClientName: вызываются напрямую.
        guard let blank = (type as AnyObject).perform(NSSelectorFromString("alloc"))?.takeUnretainedValue() as? NSObject else { return nil }
        let create = NSSelectorFromString("initWithClientName:")
        let make = unsafeBitCast(blank.method(for: create)!, to: Create.self)
        guard let ready = make(blank, create, "FishCharge")?.takeUnretainedValue() as? NSObject else { return nil }
        client = ready
    }

    private func method<T>(_ name: String, as type: T.Type) -> (T, Selector) {
        let selector = NSSelectorFromString(name)
        return (unsafeBitCast(client.method(for: selector)!, to: type), selector)
    }

    var isSupported: Bool {
        let (call, selector) = method("isMCLSupported", as: Flag.self)
        return call(client, selector)
    }

    func read() -> (limit: Int, state: Int)? {
        var error: NSError?
        let (limit, limitSelector) = method("getMCLLimitWithError:", as: ReadLimit.self)
        let value = limit(client, limitSelector, &error)
        guard error == nil else { return nil }
        let (state, stateSelector) = method("isMCLCurrentlyEnabled:", as: ReadState.self)
        let on = state(client, stateSelector, &error)
        guard error == nil else { return nil }
        return (Int(value), Int(truncatingIfNeeded: on))
    }

    func set(_ limit: Int) -> Bool {
        guard (80...100).contains(limit) else { return false }
        var error: NSError?
        let (call, selector) = method("setMCLLimit:error:", as: SetLimit.self)
        return call(client, selector, UInt8(limit), &error) && error == nil
    }

    func disable() -> Bool {
        var error: NSError?
        let (call, selector) = method("disableMCL:", as: Act.self)
        return call(client, selector, &error) && error == nil
    }

    func setThroughPreferences(_ limit: Int) -> Bool {
        // Агент и служба работают от root, поэтому настройки у них общие. Вид настроек известен только для macOS 27.
        guard (80..<100).contains(limit), geteuid() == 0,
              ProcessInfo.processInfo.operatingSystemVersion.majorVersion == 27 else { return false }
        let domain = "com.apple.smartcharging.topoffprotection" as CFString
        for (key, value) in ["MCLFeatureState": 1, "mclLimitValue": limit] {
            CFPreferencesSetValue(key as CFString, value as CFNumber, domain, kCFPreferencesCurrentUser, kCFPreferencesAnyHost)
        }
        return CFPreferencesSynchronize(domain, kCFPreferencesCurrentUser, kCFPreferencesAnyHost)
            && notify_post("com.apple.smartcharging.defaultschanged") == UInt32(NOTIFY_STATUS_OK)
    }
}

/// Держит встроенный лимит равным лимиту FishCharge и возвращает прежнюю настройку, когда он больше не нужен.
final class NativeLimit {
    enum Want: Equatable {
        case limit(Int)
        case full           // один раз зарядить до 100%
        case release        // вернуть настройку, которая была до FishCharge
    }

    enum Answer {
        case waiting        // macOS ещё не ответила
        case confirmed      // macOS подтвердила лимит
        case unavailable    // встроенного лимита нет или macOS его не приняла
    }

    /// Настройка лимита, которая была у человека до FishCharge.
    private struct Saved: Codable {
        var limit: Int
        var on: Bool
    }

    private static let path = Paths.dir + "/native-limit.json"
    private static let makeAgent: () -> LimitAgent? = { PowerUIAgent() }

    private let queue = DispatchQueue(label: "native-limit")
    private lazy var agent = Self.makeAgent()       // только из queue
    private var want: Want?
    private var started: Date?                      // идёт обращение к macOS
    private var checked = Date.distantPast
    private var result = Answer.waiting
    private(set) var supported = false
    var onAnswer: (() -> Void)?

    /// Если macOS не отвечает, лимит нельзя оставить без присмотра.
    var answer: Answer {
        if let started, Date().timeIntervalSince(started) > 15 { return .unavailable }
        return result
    }

    /// Вызывается каждые несколько секунд. К macOS обращается, только когда лимит сменился или пора его перепроверить.
    func request(_ next: Want) {
        guard started == nil else { return }
        if next == .release, !FileManager.default.fileExists(atPath: Self.path) {
            want = next     // FishCharge ничего не менял, возвращать нечего
            return
        }
        let changed = next != want
        let pause: TimeInterval = result == .unavailable ? 600 : 30
        guard changed || Date().timeIntervalSince(checked) > pause else { return }
        if changed, result == .unavailable, supported { result = .waiting }
        want = next
        started = Date()
        queue.async { [self] in
            let supported = agent?.isSupported == true
            let done = autoreleasepool { supported && apply(next) }
            DispatchQueue.main.async { [self] in
                let answer = done ? Answer.confirmed : .unavailable
                if changed || answer != result { print("macOS limit \(next): supported \(supported), \(answer)") }
                self.supported = supported
                result = answer
                started = nil
                checked = Date()
                onAnswer?()
            }
        }
    }

    private func apply(_ want: Want) -> Bool {
        guard let agent, let now = agent.read() else { return false }
        switch want {
        case .limit(let limit):
            remember(now)
            // Состояние больше 1: человек попросил macOS зарядить Mac полностью. Лимит вернётся сам.
            if now.state > 1 || (now.state == 1 && now.limit == limit) { return true }
            if agent.set(limit), confirm(limit) { return true }
            if agent.setThroughPreferences(limit), confirm(limit) { return true }
            Self.restore(agent)
            return false
        case .full:
            remember(now)
            return now.state == 0 || agent.disable()
        case .release:
            Self.restore(agent)
            return true
        }
    }

    /// Агент применяет настройку не мгновенно.
    private func confirm(_ limit: Int) -> Bool {
        for _ in 0..<15 {
            if let now = agent?.read(), now.state >= 1, now.limit == limit { return true }
            usleep(200_000)
        }
        return false
    }

    private func remember(_ now: (limit: Int, state: Int)) {
        guard !FileManager.default.fileExists(atPath: Self.path),
              let data = try? JSONEncoder().encode(Saved(limit: now.limit, on: now.state > 0)) else { return }
        try? data.write(to: URL(fileURLWithPath: Self.path), options: .atomic)
    }

    private static func restore(_ agent: LimitAgent) {
        guard let data = FileManager.default.contents(atPath: path) else { return }
        if let saved = try? JSONDecoder().decode(Saved.self, from: data), saved.on, (80..<100).contains(saved.limit) {
            _ = agent.set(saved.limit)
        } else {
            _ = agent.disable()
        }
        try? FileManager.default.removeItem(atPath: path)
    }

    /// При удалении программы: вернуть прежнюю настройку и закончить работу.
    static func releaseAndExit() -> Never {
        alarm(20)       // если macOS не отвечает, удаление не должно ждать вечно
        if FileManager.default.fileExists(atPath: path), let agent = makeAgent() { restore(agent) }
        exit(0)
    }
}

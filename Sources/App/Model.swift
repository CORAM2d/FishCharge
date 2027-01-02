import Foundation
import IOKit.ps
import ServiceManagement

// Сообщение в настройках. Хранится без текста, чтобы менять язык на лету.
enum Message {
    case saveFailed, lowPowerFailed, allowNotifications
    case autostartFailed(String)

    func text(_ s: Strings) -> String {
        switch self {
        case .saveFailed: return s.saveFailed
        case .lowPowerFailed: return s.lowPowerFailed
        case .allowNotifications: return s.allowNotifications
        case .autostartFailed(let reason): return s.autostartFailed(reason)
        }
    }
}

/// Почему значка программы не видно в строке меню.
enum IconProblem {
    case noRoom, switchedOff

    func text(_ s: Strings) -> String { self == .noRoom ? s.iconNoRoom : s.iconSwitchedOff }
}

enum UpdateStatus {
    case idle, checking, upToDate
    case available(String), downloading(String), ready(String), failed(String)

    func text(_ s: Strings) -> String? {
        switch self {
        case .idle: return nil
        case .checking: return s.updateChecking
        case .upToDate: return s.updateNone(Updater.currentVersion)
        case .available(let version): return s.updateAvailable(version)
        case .downloading(let version): return s.updateDownloading(version)
        case .ready(let version): return s.updateReady(version)
        case .failed(let reason): return s.updateFailed + ": " + reason
        }
    }
}

final class Model: ObservableObject {
    @Published var language = Language.saved { didSet { language.save(); onChange?() } }
    @Published var config = Demo.current == nil ? Config.load() ?? Config() : Config() { didSet { save() } }
    @Published var notifyLimit = Model.flag("notifyLimit") { didSet { UserDefaults.standard.set(notifyLimit, forKey: "notifyLimit") } }
    @Published var notifyLow = Model.flag("notifyLow") { didSet { UserDefaults.standard.set(notifyLow, forKey: "notifyLow") } }
    @Published var askAtHalf = Model.flag("askAtHalf") { didSet { UserDefaults.standard.set(askAtHalf, forKey: "askAtHalf") } }
    @Published var autoUpdate = Model.flag("autoUpdate") { didSet { UserDefaults.standard.set(autoUpdate, forKey: "autoUpdate"); onChange?() } }
    @Published var updateStatus = UpdateStatus.idle
    @Published var lowPower = ProcessInfo.processInfo.isLowPowerModeEnabled
    @Published var showPercent = Model.flag("showPercent") { didSet { UserDefaults.standard.set(showPercent, forKey: "showPercent"); onChange?() } }
    @Published var classicIcon = Demo.current?.classic ?? UserDefaults.standard.bool(forKey: "classicIcon") { didSet { UserDefaults.standard.set(classicIcon, forKey: "classicIcon"); onChange?() } }
    @Published var replaceSystemIcon = UserDefaults.standard.bool(forKey: "replaceSystemIcon") { didSet { UserDefaults.standard.set(replaceSystemIcon, forKey: "replaceSystemIcon"); onChange?() } }
    @Published var autostart = false        // настоящее значение приходит из readAutostart
    @Published var message: Message?
    @Published var battery: BatteryState?
    @Published var helper: HelperStatus?
    @Published var setupNeeded = Demo.current == nil && Installer.isNeeded
    @Published var installing = false       // macOS спрашивает пароль, программа ждёт ответа
    @Published var iconProblem: IconProblem?

    let telegram = TelegramLink()
    let remote = RemoteControl()
    let energy = EnergyMeter()
    let lowLevel = 20
    private var fullSawCable = false
    var onChange: (() -> Void)?
    var onInstall: (() -> Void)?
    var onUninstall: (() -> Void)?
    var onCheckUpdates: (() -> Void)?
    var strings: Strings { language.strings }

    /// macOS считает заряд низким. По этому же признаку краснеет штатный значок.
    var systemLowBattery: Bool {
        if let demo = Demo.current { return demo.percent <= 10 && !demo.pluggedIn }
        return battery?.onAC == false && IOPSGetBatteryWarningLevel() != kIOPSLowBatteryWarningNone
    }

    private static func flag(_ key: String) -> Bool {
        UserDefaults.standard.object(forKey: key) as? Bool ?? true
    }

    private func save() {
        guard Demo.current == nil else { onChange?(); return }
        do {
            let data = try JSONEncoder().encode(config.clamped)
            // Без .atomic: папка принадлежит root, пользователь может менять только сам файл.
            try data.write(to: URL(fileURLWithPath: Paths.config))
        } catch {
            message = .saveFailed
        }
        onChange?()
    }

    /// Спрашивает у macOS, включён ли автозапуск. Ответ может задержаться, поэтому запуск программы его не ждёт.
    /// После обновления macOS может забыть автозапуск, тогда он включается снова.
    func readAutostart(restoring: Bool) {
        DispatchQueue.global().async { [weak self] in
            let status = SMAppService.mainApp.status
            DispatchQueue.main.async {
                guard let self else { return }
                self.autostart = status == .enabled
                let lost = status == .notRegistered || status == .notFound
                if restoring, lost, UserDefaults.standard.bool(forKey: "autostart") { self.setAutostart(true) }
            }
        }
    }

    func setAutostart(_ on: Bool) {
        do {
            if on { try SMAppService.mainApp.register() }
            else { try SMAppService.mainApp.unregister() }
            message = nil
        } catch {
            message = .autostartFailed(error.localizedDescription)
        }
        autostart = SMAppService.mainApp.status == .enabled
        UserDefaults.standard.set(on, forKey: "autostart")
    }

    func setLowPower(_ on: Bool) {
        var c = config
        c.lowPower = PowerRequest(on: on, time: Date().timeIntervalSince1970)
        config = c
        // Служба проверяет настройки раз в 5 секунд.
        DispatchQueue.main.asyncAfter(deadline: .now() + 7) { [weak self] in
            guard let self else { return }
            self.refresh()
            self.message = self.lowPower == on ? nil : .lowPowerFailed
            self.onChange?()
        }
    }

    func setLimit(_ value: Int) {
        var c = config
        c.limit = value
        c.enabled = true
        c.full = nil
        config = c
    }

    /// Снимает просьбу о полной зарядке, когда она выполнена, кабель отключили или прошли сутки.
    func finishFullCharge() {
        guard config.full != nil, let battery else { return }
        if battery.pluggedIn { fullSawCable = true }
        guard battery.percent >= 100 || (fullSawCable && !battery.pluggedIn) || !config.fullActive else { return }
        fullSawCable = false
        config.full = nil
    }

    func refresh() {
        if let demo = Demo.current {
            lowPower = demo.lowPower
            battery = demo.battery
            helper = demo.helper
            return
        }
        lowPower = ProcessInfo.processInfo.isLowPowerModeEnabled
        battery = BatteryState.read()
        helper = FileManager.default.contents(atPath: Paths.status)
            .flatMap { try? JSONDecoder().decode(HelperStatus.self, from: $0) }
    }

    /// Кабель подключён, а заряд дошёл до лимита (без лимита до 100%). Служба держит зарядку остановленной,
    /// пока заряд не опустится ниже порога, поэтому небольшая просадка ничего не меняет.
    var limitReached: Bool {
        guard let battery else { return false }
        if serviceAlive, helper?.holding == true { return true }
        return battery.pluggedIn && !battery.charging && battery.percent >= config.target
    }

    var serviceAlive: Bool {
        guard let h = helper else { return false }
        return Date().timeIntervalSince1970 - h.updated < 60
    }

    /// Лимит держит сама macOS, Mac остаётся на питании от сети.
    var nativeLimit: Bool { serviceAlive && helper?.mode == "native" && config.target < 100 }

    /// Пояснение к лимиту на Mac, где прошивка не даёт программам остановить зарядку.
    var limitHint: String? {
        guard serviceAlive, let h = helper, config.target < 100 else { return nil }
        if h.mode == "native" { return strings.nativeHint }
        return h.mode == "adapter" && h.nativeLimit == true && config.limit < 80 ? strings.adapterHint : nil
    }

    var helperText: String {
        let s = strings
        guard serviceAlive, let h = helper else { return s.helperSilent }
        if let code = h.error {
            switch code {
            case "denied": return s.error(s.errorDenied)
            case "unsupported": return s.error(s.errorUnsupported)
            default: return s.error(code)
            }
        }
        if config.enabled, config.fullActive { return language.remote.fullActive }
        if !config.enabled || config.limit >= 100 { return s.limitOff }
        // Кабель не подключён, заряжать нечем. На лимите в режиме адаптера macOS тоже может его не видеть.
        if battery?.pluggedIn == false, !(h.mode == "adapter" && h.holding) { return s.limitIs(config.limit) }
        if h.mode == "adapter" {
            return h.holding ? s.holdingOnBattery : s.chargingToAdapter(config.limit)
        }
        if h.mode == "native", h.holding, let battery, battery.percent > config.limit + 1 { return s.nativeLowering(config.limit) }
        return h.holding ? s.holding : s.chargingTo(config.limit)
    }
}

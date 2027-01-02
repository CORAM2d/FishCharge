import Foundation
import IOKit
import IOKit.pwr_mgt

// Так службу запускает service.sh при удалении программы.
if CommandLine.arguments.dropFirst().first == "release" { NativeLimit.releaseAndExit() }

guard let smc = SMC() else {
    print("Could not open SMC")
    exit(1)
}

final class Controller {
    let smc: SMC
    let native = NativeLimit()
    var config = Config()
    var holding = false
    var chargeKeysBlocked = false
    var lastError: String?
    var handledPowerRequest = 0.0
    var handledShutdown = 0.0

    init(smc: SMC) { self.smc = smc }

    // Старые прошивки: CH0B + CH0C. Новые: CHTE.
    var hasChargeKeys: Bool {
        smc.size(of: "CHTE") > 0 || (smc.size(of: "CH0B") > 0 && smc.size(of: "CH0C") > 0)
    }
    var adapterKey: String? { ["CHIE", "CH0I"].first { smc.size(of: $0) > 0 } }

    /// Прошивка позволяет остановить зарядку напрямую.
    var controlsCharging: Bool { hasChargeKeys && !chargeKeysBlocked }

    /// Лимит держит сама macOS. Ниже 80% она его не ставит.
    var usesNativeLimit: Bool { !controlsCharging && config.target >= 80 && native.answer != .unavailable }

    var mode: String {
        if controlsCharging { return "charge" }
        if usesNativeLimit { return "native" }
        return adapterKey != nil ? "adapter" : "none"
    }

    func setCharging(_ allowed: Bool) -> Bool {
        if smc.size(of: "CHTE") > 0 { return smc.write("CHTE", allowed ? 0 : 1) }
        let b = smc.write("CH0B", allowed ? 0 : 2)
        let c = smc.write("CH0C", allowed ? 0 : 2)
        return b && c
    }

    func setAdapter(_ connected: Bool) -> Bool {
        guard let key = adapterKey else { return false }
        return smc.write(key, connected ? 0 : (key == "CHIE" ? 8 : 1))
    }

    /// Вернуть обычное поведение macOS.
    func restore() {
        if hasChargeKeys { _ = setCharging(true) }
        _ = setAdapter(true)
    }

    func apply(hold: Bool) {
        lastError = nil
        switch mode {
        case "charge":
            _ = setAdapter(true)
            if !setCharging(!hold) {
                chargeKeysBlocked = true    // прошивка не даёт писать: лимит держит macOS или адаптер
                tick()
            }
        case "native":
            _ = setAdapter(true)
        case "adapter":
            if !setAdapter(!hold) { lastError = "denied" }
        default:
            lastError = "unsupported"
        }
    }

    // Выполняется один раз на каждую свежую просьбу, чтобы не спорить с настройками macOS.
    func handlePowerRequest() {
        guard let r = config.lowPower, r.time != handledPowerRequest else { return }
        handledPowerRequest = r.time
        guard abs(Date().timeIntervalSince1970 - r.time) < 60 else { return }
        let pmset = Process()
        pmset.executableURL = URL(fileURLWithPath: "/usr/bin/pmset")
        pmset.arguments = ["-a", "lowpowermode", r.on ? "1" : "0"]
        do {
            try pmset.run()
            pmset.waitUntilExit()
        } catch {
            print("pmset: \(error)")
        }
    }

    /// Когда Mac включили.
    var bootTime: Double {
        var boot = timeval()
        var size = MemoryLayout<timeval>.stride
        guard sysctlbyname("kern.boottime", &boot, &size, nil, 0) == 0 else { return .infinity }
        return Double(boot.tv_sec)
    }

    // Просьба остаётся в файле и после выключения, поэтому выполняется, только если она свежая
    // и появилась уже после включения Mac. Иначе он выключился бы снова.
    func handleShutdownRequest() {
        guard let time = config.shutdown, time != handledShutdown else { return }
        handledShutdown = time
        guard abs(Date().timeIntervalSince1970 - time) < 30, time > bootTime + 5 else { return }
        let shutdown = Process()
        shutdown.executableURL = URL(fileURLWithPath: "/sbin/shutdown")
        shutdown.arguments = ["-h", "now"]
        do { try shutdown.run() } catch { print("shutdown: \(error)") }
    }

    func tick() {
        config = Config.load() ?? config
        handlePowerRequest()
        handleShutdownRequest()
        guard let battery = BatteryState.read() else { return }
        let limit = config.target
        if controlsCharging {
            native.request(.release)
        } else if limit < 100 {
            // Лимит ниже 80% держит адаптер, но во сне он не работает. Тогда зарядку остановит macOS на 80%.
            native.request(.limit(max(80, limit)))
        } else {
            native.request(config.fullActive ? .full : .release)
        }
        if limit >= 100 {
            holding = false
            restore()
            lastError = nil
        } else if mode == "native" {
            // macOS останавливает зарядку в паре процентов от лимита и возобновляет, когда он упадёт больше чем на 5%.
            holding = battery.pluggedIn && !battery.charging && battery.percent >= limit - 5
            apply(hold: holding)
        } else {
            if battery.percent >= limit { holding = true }
            else if battery.percent <= limit - config.resumeGap { holding = false }
            apply(hold: holding)
        }
        publish()
    }

    func publish() {
        let s = HelperStatus(mode: mode, holding: holding && lastError == nil,
                             error: lastError, updated: Date().timeIntervalSince1970,
                             nativeLimit: native.supported)
        guard let data = try? JSONEncoder().encode(s) else { return }
        try? data.write(to: URL(fileURLWithPath: Paths.status), options: .atomic)
        chmod(Paths.status, 0o644)
    }

    func willSleep() {
        guard config.target < 100 else { return }
        // Во сне служба не работает. Запрет зарядки в SMC сохраняется,
        // а отключать адаптер на время сна нельзя: батарея разрядится.
        if mode == "charge" { _ = setCharging(false) } else { _ = setAdapter(true) }
    }
}

// Глобальное состояние, доступное C-обработчику питания.
enum Global {
    static var controller: Controller!
    static var rootPort: io_connect_t = 0
}
let controller = Controller(smc: smc)
Global.controller = controller
controller.native.onAnswer = { controller.tick() }

var notifyPort: IONotificationPortRef?
var notifier: io_object_t = 0

let powerCallback: IOServiceInterestCallback = { _, _, message, argument in
    switch message {
    case 0xE000_0270:                       // можно ли уснуть
        IOAllowPowerChange(Global.rootPort, Int(bitPattern: argument))
    case 0xE000_0280:                       // засыпаем
        Global.controller.willSleep()
        IOAllowPowerChange(Global.rootPort, Int(bitPattern: argument))
    case 0xE000_0300:                       // проснулись
        Global.controller.tick()
    default:
        break
    }
}

Global.rootPort = IORegisterForSystemPower(nil, &notifyPort, powerCallback, &notifier)
if let port = notifyPort { IONotificationPortSetDispatchQueue(port, DispatchQueue.main) }

// При остановке службы возвращаем обычную зарядку. Встроенный лимит macOS остаётся: он действует и без службы,
// а Mac часто останавливает её перед выключением. При удалении программы его снимает команда release.
var signalSources: [DispatchSourceSignal] = []
for sig in [SIGTERM, SIGINT] {
    signal(sig, SIG_IGN)
    let source = DispatchSource.makeSignalSource(signal: sig, queue: .main)
    source.setEventHandler {
        controller.restore()
        try? FileManager.default.removeItem(atPath: Paths.status)
        exit(0)
    }
    source.resume()
    signalSources.append(source)
}

let timer = DispatchSource.makeTimerSource(queue: .main)
timer.schedule(deadline: .now(), repeating: .seconds(5))
timer.setEventHandler { controller.tick() }
timer.resume()

setvbuf(stdout, nil, _IOLBF, 0)     // журнал пишется сразу
dispatchMain()

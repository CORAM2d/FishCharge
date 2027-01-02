import Foundation
import IOKit
import IOKit.ps

enum Paths {
    static let dir = "/Library/Application Support/FishCharge"
    static let config = dir + "/config.json"   // пишет приложение
    static let status = dir + "/status.json"   // пишет служба
}

// Разовая просьба службе переключить энергосбережение.
struct PowerRequest: Codable, Equatable {
    var on: Bool
    var time: Double
}

struct Config: Codable, Equatable {
    var lowPower: PowerRequest?
    var full: Double?       // время просьбы один раз зарядить до 100%
    var shutdown: Double?   // время просьбы выключить Mac, не дожидаясь программ
    var enabled = true
    var limit = 80
    var resumeGap = 5   // зарядка возобновляется при limit - resumeGap

    // Служба работает от root, поэтому значения из файла всегда ограничиваются.
    var clamped: Config {
        var c = self
        c.limit = min(100, max(50, c.limit))
        c.resumeGap = min(20, max(1, c.resumeGap))
        return c
    }

    /// Просьба о полной зарядке действует не дольше суток, даже если приложение закрыто и не сняло её.
    var fullActive: Bool {
        guard let full else { return false }
        let age = Date().timeIntervalSince1970 - full
        return age > -60 && age < 24 * 3600
    }

    /// Лимит, который действует сейчас; 100, если его нет.
    var target: Int { enabled && !fullActive ? limit : 100 }

    static func load() -> Config? {
        guard let data = FileManager.default.contents(atPath: Paths.config),
              let c = try? JSONDecoder().decode(Config.self, from: data) else { return nil }
        return c.clamped
    }
}

struct HelperStatus: Codable {
    var mode: String        // "charge", "native" (лимит macOS), "adapter" или "none"
    var holding: Bool
    var error: String?      // код ошибки, текст подбирает приложение: "denied" или "unsupported"
    var updated: Double
    var nativeLimit: Bool?  // macOS умеет сама держать лимит от 80%
}

struct BatteryState {
    var percent: Int
    var onAC: Bool
    var charging: Bool
    var pluggedIn: Bool     // кабель подключён физически

    static func read() -> BatteryState? {
        let blob = IOPSCopyPowerSourcesInfo().takeRetainedValue()
        let list = IOPSCopyPowerSourcesList(blob).takeRetainedValue() as [CFTypeRef]
        for source in list {
            guard let d = IOPSGetPowerSourceDescription(blob, source)?.takeUnretainedValue() as? [String: Any],
                  d[kIOPSTypeKey] as? String == kIOPSInternalBatteryType,
                  let cur = d[kIOPSCurrentCapacityKey] as? Int,
                  let max = d[kIOPSMaxCapacityKey] as? Int, max > 0 else { continue }
            let onAC = d[kIOPSPowerSourceStateKey] as? String == kIOPSACPowerValue
            let charging = d[kIOPSIsChargingKey] as? Bool ?? false
            let plugged = registryBool("AppleRawExternalConnected") ?? registryBool("ExternalConnected") ?? onAC
            return BatteryState(percent: cur * 100 / max, onAC: onAC, charging: charging, pluggedIn: plugged || onAC)
        }
        return nil
    }

    private static func registryBool(_ key: String) -> Bool? {
        let service = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("AppleSmartBattery"))
        guard service != 0 else { return nil }
        defer { IOObjectRelease(service) }
        return IORegistryEntryCreateCFProperty(service, key as CFString, kCFAllocatorDefault, 0)?
            .takeRetainedValue() as? Bool
    }
}

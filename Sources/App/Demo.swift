import Foundation

// Показ окна и меню с заданными данными, без батареи и службы. Нужен для скриншотов:
//   FISHCHARGE_DEMO="66 battery normal settings" FishCharge -language en
// Слова: заряд; battery или charger; normal или lowpower; classic (без рыбки, не обязательно); settings или menu.
struct Demo {
    let percent: Int
    let pluggedIn: Bool
    let lowPower: Bool
    let classic: Bool
    let opens: String

    static let current: Demo? = {
        guard let value = ProcessInfo.processInfo.environment["FISHCHARGE_DEMO"] else { return nil }
        let words = value.split(separator: " ").map(String.init)
        return Demo(percent: words.first.flatMap { Int($0) } ?? 66, pluggedIn: words.contains("charger"),
                    lowPower: words.contains("lowpower"), classic: words.contains("classic"),
                    opens: words.last ?? "")
    }()

    var battery: BatteryState {
        BatteryState(percent: percent, onAC: pluggedIn, charging: pluggedIn && percent < Config().limit, pluggedIn: pluggedIn)
    }

    var helper: HelperStatus {
        HelperStatus(mode: "charge", holding: percent >= Config().limit, error: nil, updated: Date().timeIntervalSince1970)
    }
}

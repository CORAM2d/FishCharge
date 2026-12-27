import AppKit
@main struct Logic {
    @MainActor static func main() {
        let m = Model(); var bad = 0
        func t(_ name: String, _ percent: Int, charging: Bool, plugged: Bool = true, holding: Bool?, limit: Int = 80, on: Bool = true, mode: String = "charge", expect: Bool) {
            m.config = Config(lowPower: nil, enabled: on, limit: limit, resumeGap: 5)
            m.battery = BatteryState(percent: percent, onAC: plugged, charging: charging, pluggedIn: plugged)
            m.helper = holding.map { HelperStatus(mode: mode, holding: $0, error: nil, updated: Date().timeIntervalSince1970) }
            let green = m.limitReached && (plugged || (mode == "adapter" && holding == true))
            if green != expect { bad += 1 }
            print(green == expect ? "ok  " : "FAIL", green ? "green " : "normal", name)
        }
        t("charging 60 of 80", 60, charging: true, holding: false, expect: false)
        t("reached 80, held", 80, charging: false, holding: true, expect: true)
        t("reached 80, macOS still says charging", 80, charging: true, holding: true, expect: true)
        t("drifted to 77, still held", 77, charging: false, holding: true, expect: true)
        t("74, charging again", 74, charging: true, holding: false, expect: false)
        t("unplugged at 80", 80, charging: false, plugged: false, holding: true, expect: false)
        t("limit off, full", 100, charging: false, holding: false, on: false, expect: true)
        t("limit off, paused by macOS at 80", 80, charging: false, holding: false, on: false, expect: false)
        t("limit off, 99 charging", 99, charging: true, holding: false, on: false, expect: false)
        t("limit 90, macOS stops at 85", 85, charging: false, holding: false, limit: 90, expect: false)
        t("service silent, 80 not charging", 80, charging: false, holding: nil, expect: true)
        t("adapter mode, held", 80, charging: false, plugged: false, holding: true, mode: "adapter", expect: true)
        t("just plugged in at 60", 60, charging: false, holding: false, expect: false)
        print(bad == 0 ? "logic: all ok" : "logic: \(bad) FAILED")
    }
}

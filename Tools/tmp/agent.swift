import Foundation
// Настоящий агент macOS: класс найден, вызовы не роняют программу. Без батареи лимит не поддерживается.
@main struct Check { static func main() {
    setbuf(stdout, nil); print("uid", geteuid(), ProcessInfo.processInfo.operatingSystemVersionString)
    guard let a = PowerUIAgent() else { print("agent: nil"); return }
    for _ in 0..<3 { autoreleasepool { print("supported", a.isSupported, "| read", a.read() as Any, "| set 80", a.set(80), "| set 70", a.set(70), "| disable", a.disable()) } }
    print("preferences", a.setThroughPreferences(85)); usleep(500_000); print("read", a.read() as Any)
    CFPreferencesSetValue("MCLFeatureState" as CFString, nil, "com.apple.smartcharging.topoffprotection" as CFString, kCFPreferencesCurrentUser, kCFPreferencesAnyHost)
    print("done")
} }

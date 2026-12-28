import AppKit
// Что AppKit знает о собственном значке. Нужен, чтобы понять, можно ли заметить спрятанный значок.
@main struct Probe {
    @MainActor static var item: NSStatusItem!
    @MainActor static func main() {
        let app = NSApplication.shared; app.setActivationPolicy(.accessory)
        item = NSStatusBar.system.statusItem(withLength: 40)
        item.button?.title = "PRB"
        Timer.scheduledTimer(withTimeInterval: 3, repeats: false) { _ in MainActor.assumeIsolated {
            let w = item.button?.window
            print("   probe \(CommandLine.arguments.dropFirst().first ?? ""): isVisible", item.isVisible, "| frame", w?.frame ?? .zero, "| occlusion visible", w?.occlusionState.contains(.visible) ?? false,
                  "| raw", w?.occlusionState.rawValue ?? 0, "| on screen", w?.screen != nil, "| window visible", w?.isVisible ?? false)
            for s in NSScreen.screens { print("   screen", s.frame, "right area", s.auxiliaryTopRightArea ?? .zero, "safe top", s.safeAreaInsets.top) }
            exit(0)
        } }
        app.run()
    }
}

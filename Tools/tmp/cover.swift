import AppKit
// Большое активное окно другой программы, как «Системные настройки» после «Все равно открыть».
@main struct Cover {
    @MainActor static var w: NSWindow!
    @MainActor static func main() {
        let app = NSApplication.shared; app.setActivationPolicy(.regular)
        w = NSWindow(contentRect: NSRect(x: 100, y: 60, width: 1700, height: 940), styleMask: [.titled, .closable], backing: .buffered, defer: false)
        w.title = "COVER"; w.backgroundColor = NSColor(srgbRed: 0.75, green: 0.85, blue: 0.95, alpha: 1)
        w.makeKeyAndOrderFront(nil); app.activate(ignoringOtherApps: true)
        app.run()
    }
}

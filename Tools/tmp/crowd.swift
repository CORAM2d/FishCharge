import AppKit
// Занимает строку меню значками другой программы: crowd <сколько> <ширина> <секунд>
@main struct Crowd {
    @MainActor static var items: [NSStatusItem] = []
    @MainActor static func main() {
        let a = CommandLine.arguments.dropFirst().compactMap { Double($0) }
        let app = NSApplication.shared; app.setActivationPolicy(.accessory)
        for i in 0..<Int(a[0]) { let x = NSStatusBar.system.statusItem(withLength: a[1]); x.button?.title = "C\(i)"; items.append(x) }
        Timer.scheduledTimer(withTimeInterval: a[2], repeats: false) { _ in exit(0) }
        app.run()
    }
}

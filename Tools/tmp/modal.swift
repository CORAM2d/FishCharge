import AppKit
// Какой способ показать вопрос при запуске работает на macOS 26. Способ передаётся первым аргументом.
final class D: NSObject, NSApplicationDelegate {
    var item: NSStatusItem!, w: NSWindow?
    let how = CommandLine.arguments.dropFirst().first ?? "queue"
    func log(_ s: String) { FileHandle.standardError.write("\(how) \(String(format: "%.2f", ProcessInfo.processInfo.systemUptime)) \(s)\n".data(using: .utf8)!) }
    func ask() {
        let a = NSAlert(); a.messageText = "Question " + how; a.informativeText = "text"; a.addButton(withTitle: "Install"); a.addButton(withTitle: "Later")
        log("alert made"); NSApp.activate(ignoringOtherApps: true); log("activated")
        let r = a.runModal(); log("answer \(r.rawValue)")
    }
    func applicationDidFinishLaunching(_ n: Notification) {
        if how != "noitem" {
            item = NSStatusBar.system.statusItem(withLength: 40)
            if how != "noicon" { item.button?.title = "ICO" }
        }
        log("launched")
        switch how {
        case "queue": DispatchQueue.main.async { self.ask() }
        case "loop", "noitem", "noicon": RunLoop.main.perform { self.ask() }
        case "direct": ask()
        case "timer1": Timer.scheduledTimer(withTimeInterval: 1, repeats: false) { _ in self.ask() }
        case "timer3": Timer.scheduledTimer(withTimeInterval: 3, repeats: false) { _ in self.ask() }
        case "regular": NSApp.setActivationPolicy(.regular); RunLoop.main.perform { self.ask() }
        case "window": RunLoop.main.perform {
            let w = NSWindow(contentRect: NSRect(x: 300, y: 300, width: 400, height: 200), styleMask: [.titled, .closable], backing: .buffered, defer: false)
            w.isReleasedWhenClosed = false; w.title = "Window"; self.w = w; NSApp.activate(ignoringOtherApps: true); w.makeKeyAndOrderFront(nil); w.orderFrontRegardless(); self.log("window ordered") }
        case "modalwindow": RunLoop.main.perform {
            let w = NSWindow(contentRect: NSRect(x: 300, y: 300, width: 400, height: 200), styleMask: [.titled, .closable], backing: .buffered, defer: false)
            w.isReleasedWhenClosed = false; w.title = "Modal window"; self.w = w; NSApp.activate(ignoringOtherApps: true); self.log("before"); _ = NSApp.runModal(for: w); self.log("after") }
        default: break
        }
    }
}
let app = NSApplication.shared, d = D(); app.delegate = d; app.setActivationPolicy(.accessory); app.run()

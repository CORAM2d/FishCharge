import AppKit
// Значок-проба: что программа видит, когда её значок выключен в «Системные настройки» → «Строка меню».
final class Delegate: NSObject, NSApplicationDelegate {
    var item: NSStatusItem!
    var watch: NSKeyValueObservation?
    func say(_ s: String) {
        let line = Data(("   " + s + "\n").utf8), path = "/tmp/allowed.txt"
        if !FileManager.default.fileExists(atPath: path) { FileManager.default.createFile(atPath: path, contents: nil) }
        let f = FileHandle(forWritingAtPath: path)!; f.seekToEndOfFile(); f.write(line); f.closeFile()
    }
    func applicationDidFinishLaunching(_ n: Notification) {
        item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        item.button?.title = "PROBE"
        let start = Date()
        watch = item.observe(\.isVisible, options: [.new]) { [weak self] i, _ in self?.say("KVO isVisible \(i.isVisible) after \(Date().timeIntervalSince(start))") }
        for t in [0.5, 2.0, 5.0] { DispatchQueue.main.asyncAfter(deadline: .now() + t) { [self] in
            let w = item.button?.window
            say("t \(t) isVisible \(item.isVisible) frame \(w?.frame ?? .zero) screen \(w?.screen != nil) window \(w?.isVisible ?? false) occlusion \(w?.occlusionState.contains(.visible) ?? false)")
        } }
        DispatchQueue.main.asyncAfter(deadline: .now() + 5.5) { exit(0) }
    }
}
let app = NSApplication.shared, delegate = Delegate()
app.delegate = delegate; app.setActivationPolicy(.accessory); app.run()

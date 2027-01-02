import AppKit
// Программа-значок: Item <название> <ширина> <сколько>
let a = CommandLine.arguments
let app = NSApplication.shared; app.setActivationPolicy(.accessory)
var items: [NSStatusItem] = []
for i in 0..<(a.count > 3 ? Int(a[3])! : 1) {
    let x = NSStatusBar.system.statusItem(withLength: Double(a[2])!)
    x.autosaveName = "\(a[1])\(i)"
    x.button?.title = "\(a[1])\(i)"; items.append(x)
}
Timer.scheduledTimer(withTimeInterval: 3, repeats: true) { _ in
    print(items.map { "\($0.autosaveName ?? "") \($0.button?.window?.frame ?? .zero) vis \($0.isVisible) screen \(String(describing: $0.button?.window?.screen?.frame)) occl \($0.button?.window?.occlusionState.rawValue ?? 0) onscreen \($0.button?.window?.isVisible ?? false)" }.joined(separator: "; ")); fflush(stdout)
}
app.run()

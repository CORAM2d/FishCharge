import AppKit
@main struct Bar {
    @MainActor static func main() {
        let app = NSApplication.shared; app.setActivationPolicy(.accessory)
        DispatchQueue.main.async { do { try show() } catch { print(error); exit(1) } }
        app.run()
    }
    @MainActor static var items: [(String, NSStatusItem)] = []
    @MainActor static func show() throws {
        let out = CommandLine.arguments[1]
        func solid(_ c: NSColor, _ t: Bool) -> NSImage { let i = NSImage(size: NSSize(width: 26, height: 12), flipped: false) { r in c.setFill(); r.fill(); return true }; i.isTemplate = t; i.cacheMode = .never; return i }
        let list: [(String, NSImage)] = [
            ("template solid", solid(.black, true)), ("labelColor", solid(.labelColor, false)), ("white alpha 1", solid(.white, false)), ("black alpha 1", solid(.black, false)),
            ("charging 80", statusIcon(IconState(percent: 80, pluggedIn: true, classic: true), description: "")),
            ("limit 80", statusIcon(IconState(percent: 80, pluggedIn: true, classic: true, limitReached: true), description: "")),
            ("limit 60", statusIcon(IconState(percent: 60, pluggedIn: true, classic: true, limitReached: true), description: "")),
            ("limit 80 low power", statusIcon(IconState(percent: 80, lowPower: true, pluggedIn: true, classic: true, limitReached: true), description: ""))]
        for (name, image) in list.reversed() { let i = NSStatusBar.system.statusItem(withLength: 40); i.button?.image = image; items.append((name, i)) }
        DispatchQueue.main.asyncAfter(deadline: .now() + 4) { do { try measure(out) } catch { print(error) }; exit(0) }
    }
    @MainActor static func measure(_ out: String) throws {
        let screen = NSScreen.screens[0]
        let shot = Process(); shot.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture"); shot.arguments = ["-x", out + ".full.png"]; try shot.run(); shot.waitUntilExit()
        let rep = NSBitmapImageRep(data: try Data(contentsOf: URL(fileURLWithPath: out + ".full.png")))!
        let k = CGFloat(rep.pixelsWide) / screen.frame.width
        print("screen", screen.frame.size, "scale", screen.backingScaleFactor, "shot", rep.pixelsWide, rep.pixelsHigh, "samples", rep.samplesPerPixel)
        func px(_ x: CGFloat, _ y: CGFloat) -> [Int] { var p = [Int](repeating: 0, count: 5); rep.getPixel(&p, atX: Int(x * k), y: Int((screen.frame.maxY - y) * k)); return Array(p[0..<3]) }
        var lo = CGFloat.infinity, hi: CGFloat = 0
        for (name, item) in items.reversed() {
            guard let b = item.button, let w = b.window else { print(name, "no window"); continue }
            let f = w.frame; lo = min(lo, f.minX); hi = max(hi, f.maxX)
            var label = ""; b.effectiveAppearance.performAsCurrentDrawingAppearance { label = NSColor.labelColor.usingColorSpace(.sRGB).map { "\($0.redComponent) a \($0.alphaComponent)" } ?? "?" }
            // центр полосы у верхнего края корпуса, вне цифр: 4 пункта от левого края значка, 1 пункт от верха
            let left = f.midX - 13, top = f.midY + 6
            print(name, "| frame", f, "| look", b.effectiveAppearance.name.rawValue, "| label", label, "| bg", px(f.minX + 2, f.midY), "| body", px(left + 6, top - 1), "| track", px(left + 21, top - 1))
        }
        let crop = rep.cgImage!.cropping(to: CGRect(x: (lo - 4) * k, y: 0, width: (hi - lo + 8) * k, height: (screen.frame.maxY - items[0].1.button!.window!.frame.minY + 4) * k))!
        try NSBitmapImageRep(cgImage: crop).representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: out))
    }
}

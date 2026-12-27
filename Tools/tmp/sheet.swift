import AppKit
@main struct Sheet {
    static func main() throws {
        let bars: [(NSColor, Bool)] = [(NSColor(srgbRed: 25/255, green: 44/255, blue: 61/255, alpha: 1), true), (NSColor(srgbRed: 95/255, green: 115/255, blue: 115/255, alpha: 1), true),
                                       (NSColor(srgbRed: 88/255, green: 132/255, blue: 190/255, alpha: 1), true), (NSColor(white: 236/255, alpha: 1), false), (NSColor(srgbRed: 170/255, green: 205/255, blue: 235/255, alpha: 1), false)]
        let states = [IconState(percent: 80, pluggedIn: true, classic: true), IconState(percent: 80, pluggedIn: true, classic: true, limitReached: true),
                      IconState(percent: 60, pluggedIn: true, classic: true, limitReached: true), IconState(percent: 100, pluggedIn: true, classic: true, limitReached: true),
                      IconState(percent: 80, lowPower: true, pluggedIn: true, classic: true), IconState(percent: 80, lowPower: true, pluggedIn: true, classic: true, limitReached: true),
                      IconState(percent: 60, lowPower: true, pluggedIn: true, classic: true, limitReached: true), IconState(percent: 80, pluggedIn: true, showPercent: false, classic: true, limitReached: true),
                      IconState(percent: 9, classic: true, lowBattery: true), IconState(percent: 80, classic: true, limitReached: true), IconState(percent: 80, pluggedIn: true, limitReached: true)]
        let w = 34, h = 20
        let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 2 * w * states.count, pixelsHigh: 2 * h * bars.count, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
        rep.size = NSSize(width: w * states.count, height: h * bars.count)
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
        for (row, (color, dark)) in bars.enumerated() {
            NSAppearance(named: dark ? .darkAqua : .aqua)!.performAsCurrentDrawingAppearance {
                for (i, s) in states.enumerated() {
                    let y = h * (bars.count - 1 - row)
                    color.setFill(); NSRect(x: w * i, y: y, width: w, height: h).fill()
                    let icon = statusIcon(s, description: ""), r = NSRect(x: w * i + 4, y: y + 4, width: 26, height: 12)
                    if icon.isTemplate {
                        NSImage(size: icon.size, flipped: false) { b in icon.draw(in: b); NSColor(white: dark ? 1 : 0, alpha: 1).set(); b.fill(using: .sourceAtop); return true }.draw(in: r, from: .zero, operation: .sourceOver, fraction: 0.9)
                    } else { icon.draw(in: r) }
                }
            }
        }
        try rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: CommandLine.arguments[1]))
    }
}

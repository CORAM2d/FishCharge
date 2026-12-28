import AppKit

// Настоящие снимки собранной программы для GitHub: окно настроек, меню и виды значка.
// Данные батареи условные (FISHCHARGE_DEMO), потому что на сборочном Mac её нет.
// Собирается вместе с Sources/App/Icon.swift, запуск: screenshots <FishCharge.app> <папка>
@main
struct Screenshots {
    static let app = CommandLine.arguments[1]
    static let folder = URL(fileURLWithPath: CommandLine.arguments[2])

    static func main() throws {
        let icons: [(String, IconState)] = [
            ("green-battery", IconState(percent: 85)),
            ("green-charging", IconState(percent: 85, pluggedIn: true)),
            ("yellow-battery", IconState(percent: 45, lowPower: true)),
            ("yellow-charging", IconState(percent: 45, lowPower: true, pluggedIn: true)),
            ("classic-battery", IconState(percent: 85, classic: true)),
            ("classic-charging", IconState(percent: 85, pluggedIn: true, classic: true)),
            ("classic-hold", IconState(percent: 85, pluggedIn: true, classic: true, limitReached: true)),
            ("classic-yellow-battery", IconState(percent: 45, lowPower: true, classic: true)),
            ("classic-yellow-charging", IconState(percent: 45, lowPower: true, pluggedIn: true, classic: true)),
            ("classic-yellow-hold", IconState(percent: 85, lowPower: true, pluggedIn: true, classic: true, limitReached: true)),
        ]
        for (name, state) in icons { try drawIcon(state, to: "icon-\(name).png") }

        for language in ["en", "pl", "ru"] {
            try shoot("66 charger normal settings", language, layer: 0, to: "settings-\(language).png")
            try shoot("66 charger normal menu", language, layer: Int(CGWindowLevelForKey(.popUpMenuWindow)), to: "menu-\(language).png")
        }
    }

    /// Запускает программу, находит её окно на нужном уровне и снимает его средствами macOS.
    static func shoot(_ demo: String, _ language: String, layer: Int, to name: String) throws {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: app + "/Contents/MacOS/FishCharge")
        process.arguments = ["-language", language]
        process.environment = ProcessInfo.processInfo.environment.merging(["FISHCHARGE_DEMO": demo]) { $1 }
        try process.run()
        defer { process.terminate() }

        for _ in 0..<20 {
            Thread.sleep(forTimeInterval: 0.5)
            guard let window = window(of: process.processIdentifier, layer: layer) else { continue }
            Thread.sleep(forTimeInterval: 1.5)     // окно дорисовывается
            let file = folder.appendingPathComponent(name)
            let capture = Process()
            capture.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture")
            capture.arguments = ["-x", "-o", "-l", String(window), file.path]
            try capture.run()
            capture.waitUntilExit()
            guard let image = NSImage(contentsOf: file) else { break }
            print("\(name): \(Int(image.size.width))×\(Int(image.size.height))")
            return
        }
        print("\(name): window not found")
        exit(1)
    }

    static func window(of pid: pid_t, layer: Int) -> Int? {
        let list = CGWindowListCopyWindowInfo(.optionOnScreenOnly, kCGNullWindowID) as? [[String: Any]] ?? []
        return list.first {
            $0[kCGWindowOwnerPID as String] as? pid_t == pid && $0[kCGWindowLayer as String] as? Int == layer
        }?[kCGWindowNumber as String] as? Int
    }

    /// Значок рисует код самой программы, в шесть раз крупнее, на цвете светлой строки меню.
    static func drawIcon(_ state: IconState, to name: String) throws {
        let icon = statusIcon(state, description: "")
        let margin: CGFloat = 2, scale: CGFloat = 6
        let size = NSSize(width: (icon.size.width + 2 * margin) * scale, height: (icon.size.height + 2 * margin) * scale)
        guard let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(size.width), pixelsHigh: Int(size.height),
                                            bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                                            colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0),
              let context = NSGraphicsContext(bitmapImageRep: bitmap) else { throw CocoaError(.fileWriteUnknown) }
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = context
        NSColor(white: 0.925, alpha: 1).setFill()
        NSRect(origin: .zero, size: size).fill()
        icon.draw(in: NSRect(x: margin * scale, y: margin * scale, width: icon.size.width * scale, height: icon.size.height * scale))
        NSGraphicsContext.restoreGraphicsState()
        guard let png = bitmap.representation(using: .png, properties: [:]) else { throw CocoaError(.fileWriteUnknown) }
        try png.write(to: folder.appendingPathComponent(name))
    }
}

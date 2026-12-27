import AppKit
import SwiftUI

// Снимки настоящего окна настроек для GitHub. Данные батареи условные: на сборочном Mac её нет.
// Собирается вместе с Sources/Shared и Sources/App (без main.swift), запуск: FishCharge <папка>
@main
struct Screenshots {
    static func main() throws {
        let folder = URL(fileURLWithPath: CommandLine.arguments[1])
        let app = NSApplication.shared
        app.setActivationPolicy(.regular)
        app.finishLaunching()
        app.appearance = NSAppearance(named: .aqua)

        for language in [Language.en, .pl, .ru] {
            let model = Model()
            model.language = language
            model.showPercent = true
            model.lowPower = false
            model.battery = BatteryState(percent: 80, onAC: true, charging: false, pluggedIn: true)
            model.helper = HelperStatus(mode: "charge", holding: true, error: nil,
                                        updated: Date().timeIntervalSince1970)
            model.message = nil

            let window = NSWindow(contentViewController: NSHostingController(rootView: SettingsView(model: model)))
            window.title = "FishCharge"
            window.styleMask = [.titled, .closable]
            window.isReleasedWhenClosed = false
            window.center()
            window.makeKeyAndOrderFront(nil)
            app.activate(ignoringOtherApps: true)
            RunLoop.main.run(until: Date().addingTimeInterval(2))

            let file = folder.appendingPathComponent("settings-\(language.rawValue).png")
            try capture(window, to: file)
            window.close()
        }
    }

    /// Снимок окна средствами macOS; если система не разрешила, окно рисует себя само.
    static func capture(_ window: NSWindow, to file: URL) throws {
        let tool = Process()
        tool.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture")
        tool.arguments = ["-x", "-o", "-l", String(window.windowNumber), file.path]
        try tool.run()
        let deadline = Date().addingTimeInterval(15)
        while tool.isRunning && Date() < deadline { RunLoop.main.run(until: Date().addingTimeInterval(0.1)) }
        if tool.isRunning { tool.terminate() }
        if let size = try? file.resourceValues(forKeys: [.fileSizeKey]).fileSize, size > 0 {
            print("\(file.lastPathComponent): screencapture")
            return
        }
        guard let view = window.contentView?.superview,
              let bitmap = view.bitmapImageRepForCachingDisplay(in: view.bounds) else {
            throw CocoaError(.fileWriteUnknown)
        }
        view.cacheDisplay(in: view.bounds, to: bitmap)
        guard let png = bitmap.representation(using: .png, properties: [:]) else { throw CocoaError(.fileWriteUnknown) }
        try png.write(to: file)
        print("\(file.lastPathComponent): cacheDisplay")
    }
}

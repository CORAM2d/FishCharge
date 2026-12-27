import AppKit
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate {
    let model = Model()
    let notifier = Notifier()
    var statusItem: NSStatusItem!
    var window: NSWindow?
    var timer: Timer?

    let infoItem = NSMenuItem(title: "", action: nil, keyEquivalent: "")
    let stateItem = NSMenuItem(title: "", action: nil, keyEquivalent: "")
    let limitMenu = NSMenu()
    // Названия пунктов задаёт applyLanguage().
    let limitItem = NSMenuItem(title: "", action: nil, keyEquivalent: "")
    let settingsItem = NSMenuItem(title: "", action: #selector(AppDelegate.openSettings), keyEquivalent: ",")
    let systemBatteryItem = NSMenuItem(title: "", action: #selector(AppDelegate.openSystemBattery), keyEquivalent: "")
    let quitItem = NSMenuItem(title: "", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
    var shownLanguage: Language?
    let powerItem = NSMenuItem(title: "", action: nil, keyEquivalent: "")

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

        let menu = NSMenu()
        menu.addItem(infoItem)
        menu.addItem(stateItem)
        menu.addItem(.separator())

        for value in [60, 70, 80, 85, 90, 100] {
            let item = NSMenuItem(title: "\(value)%", action: #selector(chooseLimit(_:)), keyEquivalent: "")
            item.tag = value
            item.target = self
            limitMenu.addItem(item)
        }
        limitItem.submenu = limitMenu
        menu.addItem(limitItem)

        powerItem.action = #selector(toggleLowPower)
        powerItem.target = self
        menu.addItem(powerItem)

        for item in [settingsItem, systemBatteryItem] {
            item.target = self
            menu.addItem(item)
        }
        menu.addItem(.separator())
        menu.addItem(quitItem)
        statusItem.menu = menu

        notifier.onEnableLowPower = { [weak self] in self?.model.setLowPower(true) }
        notifier.onOpenQuestion = { [weak self] in self?.askAboutLowPower() }
        notifier.start { [weak self] in
            self?.model.message = .allowNotifications
        }
        model.onChange = { [weak self] in
            DispatchQueue.main.async { self?.refresh() }
        }

        // Цвет значка меняется сразу, даже если режим переключили в настройках macOS.
        NotificationCenter.default.addObserver(forName: .NSProcessInfoPowerStateDidChange, object: nil, queue: .main) { [weak self] _ in
            self?.refresh()
        }

        let t = Timer(timeInterval: 5, target: self, selector: #selector(refresh), userInfo: nil, repeats: true)
        RunLoop.main.add(t, forMode: .common)
        timer = t
        refresh()
    }

    func applyLanguage() {
        guard shownLanguage != model.language else { return }
        shownLanguage = model.language
        let s = model.strings
        limitItem.title = s.chargeLimit
        powerItem.title = s.lowPowerMode
        settingsItem.title = s.settings
        systemBatteryItem.title = s.systemBattery
        quitItem.title = s.quit
        notifier.setStrings(s)
    }

    @objc func refresh() {
        applyLanguage()
        model.refresh()
        let s = model.strings
        for item in limitMenu.items {
            item.state = model.config.enabled && item.tag == model.config.limit ? .on : .off
        }
        stateItem.title = model.helperText
        powerItem.state = model.lowPower ? .on : .off
        guard let b = model.battery else {
            infoItem.title = s.noBattery
            statusItem.button?.image = statusIcon(percent: nil, lowPower: model.lowPower, pluggedIn: false,
                                                  showPercent: false, description: s.noBattery)
            return
        }
        infoItem.title = "\(s.charge(b.percent)) · \(b.pluggedIn ? s.cableConnected : s.onBattery)"
        // В режиме адаптера на лимите macOS может считать кабель отключённым.
        let adapterHold = model.helper?.mode == "adapter" && model.helper?.holding == true
        statusItem.button?.image = statusIcon(percent: b.percent, lowPower: model.lowPower,
                                              pluggedIn: b.pluggedIn || adapterHold, showPercent: model.showPercent,
                                              description: s.charge(b.percent))
        notifier.check(b, config: model.config, notifyLimit: model.notifyLimit,
                       notifyLow: model.notifyLow, low: model.lowLevel,
                       adapterHold: adapterHold,
                       askAtHalf: model.askAtHalf)
    }

    @objc func toggleLowPower() {
        model.setLowPower(!model.lowPower)
    }

    // Открывается, если нажать на само уведомление.
    func askAboutLowPower() {
        let s = model.strings
        let alert = NSAlert()
        alert.messageText = s.askTitle
        alert.informativeText = s.askBody
        alert.addButton(withTitle: s.askYes)
        alert.addButton(withTitle: s.no)
        NSApp.activate(ignoringOtherApps: true)
        if alert.runModal() == .alertFirstButtonReturn { model.setLowPower(true) }
    }

    @objc func chooseLimit(_ sender: NSMenuItem) {
        var c = model.config
        c.limit = sender.tag
        c.enabled = true
        model.config = c
    }

    @objc func openSettings() {
        if window == nil {
            let w = NSWindow(contentViewController: NSHostingController(rootView: SettingsView(model: model)))
            w.title = "FishCharge"
            w.styleMask = [.titled, .closable]
            w.isReleasedWhenClosed = false
            w.center()
            window = w
        }
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
    }

    @objc func openSystemBattery() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.Battery-Settings.extension") {
            NSWorkspace.shared.open(url)
        }
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()

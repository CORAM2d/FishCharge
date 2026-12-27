import AppKit
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    let model = Model()
    let notifier = Notifier()
    var statusItem: NSStatusItem!
    var window: NSWindow?
    var timer: Timer?

    let infoItem = NSMenuItem(title: "", action: nil, keyEquivalent: "")
    let stateItem = NSMenuItem(title: "", action: nil, keyEquivalent: "")
    let energyItem = NSMenuItem(title: "", action: nil, keyEquivalent: "")
    let limitMenu = NSMenu()
    // Названия пунктов задаёт applyLanguage().
    let limitItem = NSMenuItem(title: "", action: nil, keyEquivalent: "")
    let settingsItem = NSMenuItem(title: "", action: #selector(AppDelegate.openSettings), keyEquivalent: ",")
    let systemBatteryItem = NSMenuItem(title: "", action: #selector(AppDelegate.openSystemBattery), keyEquivalent: "")
    let setupItem = NSMenuItem(title: "", action: #selector(AppDelegate.offerSetup), keyEquivalent: "")
    let quitItem = NSMenuItem(title: "", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
    let updateItem = NSMenuItem(title: "", action: #selector(AppDelegate.updateClicked), keyEquivalent: "")
    var shownLanguage: Language?

    var menuIsOpen = false
    var updateInProgress = false
    var readyUpdate: Updater.Ready?
    var nextUpdateCheck = Date().addingTimeInterval(30)
    let powerItem = NSMenuItem(title: "", action: nil, keyEquivalent: "")

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

        let menu = NSMenu()
        menu.delegate = self
        menu.addItem(infoItem)
        menu.addItem(stateItem)
        menu.addItem(energyItem)
        setupItem.target = self
        menu.addItem(setupItem)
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

        for item in [systemBatteryItem, updateItem, settingsItem] { item.target = self }
        menu.addItem(systemBatteryItem)
        menu.addItem(.separator())
        menu.addItem(updateItem)
        menu.addItem(settingsItem)
        menu.addItem(quitItem)
        statusItem.menu = menu

        notifier.onCopy = { [weak self] in self?.model.telegram.send($0) }
        model.telegram.restore()
        notifier.onEnableLowPower = { [weak self] in self?.model.setLowPower(true) }
        notifier.onOpenQuestion = { [weak self] in self?.askAboutLowPower() }
        model.onInstall = { [weak self] in self?.offerSetup() }
        model.onUninstall = { [weak self] in self?.offerUninstall() }
        notifier.onOpenUpdate = { [weak self] in self?.installReadyUpdate() }
        model.onCheckUpdates = { [weak self] in self?.updateClicked() }
        if Demo.current == nil { notifier.start { [weak self] in
            self?.model.message = .allowNotifications
        } }
        model.onChange = { [weak self] in
            DispatchQueue.main.async { self?.refresh() }
        }

        model.energy.onChange = model.onChange

        // Цвет значка меняется сразу, даже если режим переключили в настройках macOS.
        NotificationCenter.default.addObserver(forName: .NSProcessInfoPowerStateDidChange, object: nil, queue: .main) { [weak self] _ in
            self?.refresh()
        }

        let t = Timer(timeInterval: 5, target: self, selector: #selector(refresh), userInfo: nil, repeats: true)
        RunLoop.main.add(t, forMode: .common)
        timer = t
        refresh()

        if let demo = Demo.current {
            DispatchQueue.main.async { [weak self] in
                if demo.opens == "settings" { self?.openSettings() }
                if demo.opens == "menu" { self?.statusItem.button?.performClick(nil) }
            }
            return
        }
        if model.setupNeeded {
            DispatchQueue.main.async { [weak self] in self?.offerSetup() }
        }
        let defaults = UserDefaults.standard
        if let last = defaults.object(forKey: "lastUpdateCheck") as? Date {
            nextUpdateCheck = max(nextUpdateCheck, last.addingTimeInterval(24 * 3600))
        }
        if let previous = defaults.string(forKey: "lastVersion"), Updater.isNewer(Updater.currentVersion, than: previous) {
            notifier.updateDone(Updater.currentVersion)
            model.restoreAutostart()
        }
        defaults.set(Updater.currentVersion, forKey: "lastVersion")
    }

    func applicationWillTerminate(_ notification: Notification) { model.energy.save() }

    func menuWillOpen(_ menu: NSMenu) { menuIsOpen = true }
    func menuDidClose(_ menu: NSMenu) { menuIsOpen = false }

    // MARK: обновления

    @objc func updateClicked() {
        if readyUpdate != nil { installReadyUpdate() } else { checkForUpdates(manual: true) }
    }

    func checkForUpdates(manual: Bool) {
        guard !updateInProgress else { return }
        updateInProgress = true
        model.updateStatus = .checking
        Task { @MainActor [weak self] in
            await self?.runUpdateCheck(manual: manual)
            self?.updateInProgress = false
            self?.refresh()
        }
    }

    @MainActor
    private func runUpdateCheck(manual: Bool) async {
        do {
            let found = try await Updater.latest()
            UserDefaults.standard.set(Date(), forKey: "lastUpdateCheck")
            nextUpdateCheck = Date().addingTimeInterval(24 * 3600)
            guard let update = found else {
                model.updateStatus = .upToDate
                if manual { showInfo(model.strings.updateNone(Updater.currentVersion)) }
                return
            }
            model.updateStatus = .available(update.version)
            if manual && !confirmUpdate(update) { return }
            model.updateStatus = .downloading(update.version)
            let ready = try await Updater.download(update)
            readyUpdate = ready
            model.updateStatus = .ready(ready.version)
            if manual {
                installReadyUpdate()
            } else if ready.needsPassword {
                notifier.updateReady(ready.version)
            }
        } catch {
            nextUpdateCheck = Date().addingTimeInterval(3600)
            model.updateStatus = .failed(error.localizedDescription)
            if manual { showError(model.strings.updateFailed, error.localizedDescription) }
        }
    }

    func confirmUpdate(_ update: Updater.Update) -> Bool {
        let s = model.strings
        let alert = NSAlert()
        alert.messageText = s.updateAvailable(update.version)
        alert.informativeText = s.updateAskBody
        alert.addButton(withTitle: s.setupInstall)
        alert.addButton(withTitle: s.later)
        alert.addButton(withTitle: s.updateWhatsNew)
        NSApp.activate(ignoringOtherApps: true)
        let answer = alert.runModal()
        if answer == .alertThirdButtonReturn { NSWorkspace.shared.open(update.page) }
        return answer == .alertFirstButtonReturn
    }

    /// Установка по просьбе пользователя. Пароль нужен, если изменилась служба или нет прав на замену программы.
    func installReadyUpdate() {
        guard let ready = readyUpdate else { return }
        guard FileManager.default.fileExists(atPath: ready.appPath) else {
            readyUpdate = nil       // временная папка очищена, скачиваем заново
            checkForUpdates(manual: true)
            return
        }
        if !ready.needsPassword, (try? Installer.replaceApp(with: ready.appPath)) != nil {
            Installer.relaunchInstalledCopy()
            return
        }
        let s = model.strings
        NSApp.activate(ignoringOtherApps: true)
        switch Installer.install(from: ready.appPath, prompt: s.setupPrompt) {
        case .cancelled: break
        case .failed(let details): showError(s.updateFailed, details)
        case .done: Installer.relaunchInstalledCopy()
        }
    }

    /// Автоматический режим: проверка раз в день и установка, когда программой не пользуются.
    func updateAutomatically() {
        guard model.autoUpdate, Demo.current == nil, !model.setupNeeded, !updateInProgress else { return }
        if let ready = readyUpdate {
            let idle = !menuIsOpen && NSApp.modalWindow == nil && window?.isVisible != true
            guard idle, !ready.needsPassword else { return }
            do {
                try Installer.replaceApp(with: ready.appPath)
                Installer.relaunchInstalledCopy()
            } catch {
                readyUpdate?.needsPassword = true
                notifier.updateReady(ready.version)
            }
        } else if Date() >= nextUpdateCheck, NSApp.modalWindow == nil {
            checkForUpdates(manual: false)
        }
    }

    func showInfo(_ title: String) {
        let alert = NSAlert()
        alert.messageText = title
        NSApp.activate(ignoringOtherApps: true)
        alert.runModal()
    }

    // Установка и обновление. Окно с паролем показывает macOS.
    @objc func offerSetup() {
        let s = model.strings
        let alert = NSAlert()
        alert.messageText = s.setupTitle(Updater.currentVersion)
        alert.informativeText = s.setupBody
        alert.addButton(withTitle: s.setupInstall)
        alert.addButton(withTitle: s.later)
        NSApp.activate(ignoringOtherApps: true)
        guard alert.runModal() == .alertFirstButtonReturn else { return }

        switch Installer.install(prompt: s.setupPrompt) {
        case .cancelled:
            break
        case .failed(let details):
            showError(s.setupFailed, details)
        case .done:
            if Bundle.main.bundlePath != Installer.appPath {
                Installer.relaunchInstalledCopy()
                return
            }
            model.message = nil
        }
        model.setupNeeded = Installer.isNeeded
        refresh()
    }

    func offerUninstall() {
        let s = model.strings
        let alert = NSAlert()
        alert.alertStyle = .warning
        alert.messageText = s.removeTitle
        alert.informativeText = s.removeBody
        alert.addButton(withTitle: s.removeConfirm)
        alert.addButton(withTitle: s.cancel)
        NSApp.activate(ignoringOtherApps: true)
        guard alert.runModal() == .alertFirstButtonReturn else { return }

        // Автозапуск снимается, пока программа ещё на месте. Если удаление не состоялось, возвращаем его.
        let autostart = model.autostart
        if autostart { model.setAutostart(false) }
        switch Installer.uninstall(prompt: s.removePrompt) {
        case .cancelled:
            if autostart { model.setAutostart(true) }
        case .failed(let details):
            if autostart { model.setAutostart(true) }
            showError(s.removeFailed, details)
        case .done:
            model.telegram.disconnect()
            model.energy.remove()
            NSApp.terminate(nil)
        }
    }

    func showError(_ title: String, _ details: String) {
        let alert = NSAlert()
        alert.alertStyle = .critical
        alert.messageText = title
        alert.informativeText = String(details.suffix(1500))
        alert.runModal()
    }

    func applyLanguage() {
        guard shownLanguage != model.language else { return }
        shownLanguage = model.language
        let s = model.strings
        limitItem.title = s.chargeLimit
        setupItem.title = s.setupItem
        powerItem.title = s.lowPowerMode
        settingsItem.title = s.settings
        systemBatteryItem.title = s.systemBattery
        quitItem.title = s.quit
        if Demo.current == nil { notifier.setStrings(s) }
    }

    @objc func refresh() {
        applyLanguage()
        model.refresh()
        model.energy.tick()
        updateAutomatically()
        let s = model.strings
        energyItem.isHidden = !model.energy.showInMenu
        let period = model.energy.periodText(model.language)
        energyItem.title = s.energyMenu(model.energy.amountText(model.language), model.energy.period == nil ? period.lowercased() : period)
        updateItem.title = readyUpdate.map { s.installUpdate($0.version) } ?? s.checkUpdates
        for item in limitMenu.items {
            item.state = model.config.enabled && item.tag == model.config.limit ? .on : .off
        }
        stateItem.title = model.helperText
        setupItem.isHidden = !model.setupNeeded && model.serviceAlive
        powerItem.state = model.lowPower ? .on : .off
        guard let b = model.battery else {
            infoItem.title = s.noBattery
            statusItem.button?.image = statusIcon(IconState(lowPower: model.lowPower, classic: model.classicIcon),
                                                  description: s.noBattery)
            return
        }
        infoItem.title = "\(s.charge(b.percent)) · \(b.pluggedIn ? s.cableConnected : s.onBattery)"
        // В режиме адаптера на лимите macOS может считать кабель отключённым.
        let adapterHold = model.helper?.mode == "adapter" && model.helper?.holding == true
        statusItem.button?.image = statusIcon(IconState(
            percent: b.percent, lowPower: model.lowPower, pluggedIn: b.pluggedIn || adapterHold,
            showPercent: model.showPercent, classic: model.classicIcon,
            onHold: adapterHold || !b.charging, lowBattery: model.systemLowBattery
        ), description: s.charge(b.percent))
        guard Demo.current == nil else { return }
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
            w.styleMask = [.titled, .closable, .resizable]
            w.isReleasedWhenClosed = false
            // Все разделы видны сразу, если хватает экрана.
            let screen = NSScreen.main?.visibleFrame.height ?? 800
            w.setContentSize(NSSize(width: 440, height: min(900, screen - 60)))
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

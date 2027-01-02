import AppKit
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    let model = Model()
    let notifier = Notifier()
    var statusItem: NSStatusItem!
    var window: NSWindow?
    var setupWindow: NSWindow?
    var timer: Timer?
    private let menu = NSMenu()
    private var iconShownAt = Date()
    private var iconPinned = false
    private var systemIconHidden: Bool?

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
        let openedByPerson = !startedAtLogin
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
        showIcon(pinned: Demo.current == nil && model.replaceSystemIcon)
        NSApp.mainMenu = shortcuts()

        notifier.onCopy = { [weak self] in self?.model.telegram.send($0) }
        model.remote.attach(to: model)
        model.telegram.restore()
        notifier.onEnableLowPower = { [weak self] in self?.model.setLowPower(true) }
        notifier.onOpenQuestion = { [weak self] in self?.fromRunLoop { $0.askAboutLowPower() } }
        model.onInstall = { [weak self] in self?.offerSetup() }
        model.onUninstall = { [weak self] in self?.offerUninstall() }
        notifier.onOpenUpdate = { [weak self] in self?.fromRunLoop { $0.installReadyUpdate() } }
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
        let defaults = UserDefaults.standard
        let previous = defaults.string(forKey: "lastVersion") ?? Updater.currentVersion
        let updated = Updater.isNewer(Updater.currentVersion, than: previous)
        if updated { notifier.updateDone(Updater.currentVersion) }
        defaults.set(Updater.currentVersion, forKey: "lastVersion")
        model.readAutostart(restoring: updated)

        // Значок может быть не виден: его закрывает вырез экрана или не показывает macOS. Поэтому, если программу
        // открыл человек, всегда появляется окно. После входа в систему и после обновления хватает значка.
        if model.setupNeeded {
            fromRunLoop { $0.offerSetup() }
        } else if openedByPerson && !updated {
            fromRunLoop { $0.openSettings() }
        }
    }

    /// Программу запустила сама macOS при входе в систему. Узнать это можно только во время запуска.
    private var startedAtLogin: Bool {
        let event = NSAppleEventManager.shared().currentAppleEvent
        return event?.eventID == kAEOpenApplication
            && event?.paramDescriptor(forKeyword: keyAEPropData)?.enumCodeValue == keyAELaunchedAsLogInItem
    }

    /// Программу открыли ещё раз. Обычно это значит, что её не нашли на экране.
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        if let question = NSApp.modalWindow {
            bringToFront(question)
        } else if model.setupNeeded {
            fromRunLoop { $0.offerSetup() }
        } else {
            openSettings()
        }
        return false
    }

    /// Mac выключают по просьбе из Telegram. FishCharge закрывается последним, чтобы сообщить, если выключение сорвётся.
    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        model.remote.delaysQuit { NSApp.reply(toApplicationShouldTerminate: $0) } ? .terminateLater : .terminateNow
    }

    func applicationWillTerminate(_ notification: Notification) {
        model.energy.save()
        if Demo.current == nil { SystemBatteryIcon.restore() }      // без FishCharge Mac не остаётся без значка батареи
    }

    func menuWillOpen(_ menu: NSMenu) { menuIsOpen = true }
    func menuDidClose(_ menu: NSMenu) { menuIsOpen = false }

    // MARK: окна

    /// Этого меню на экране нет, но без него в окнах не работают ⌘V, ⌘C, ⌘A и ⌘W.
    private func shortcuts() -> NSMenu {
        let edit = NSMenu()
        for (action, key) in [(#selector(NSText.cut(_:)), "x"), (#selector(NSText.copy(_:)), "c"), (#selector(NSText.paste(_:)), "v"),
                              (#selector(NSText.selectAll(_:)), "a"), (#selector(NSWindow.performClose(_:)), "w")] {
            edit.addItem(withTitle: key, action: action, keyEquivalent: key)
        }
        let main = NSMenu()
        main.addItem(withTitle: "", action: nil, keyEquivalent: "").submenu = edit
        return main
    }

    /// Выполняет действие из цикла событий. Окно с вопросом, открытое прямо из блока главной очереди,
    /// остановило бы всю очередь, пока на него не ответят.
    private func fromRunLoop(_ action: @escaping (AppDelegate) -> Void) {
        RunLoop.main.perform { [weak self] in
            if let self { action(self) }
        }
    }

    /// Поднимает окно над чужими. macOS 14 и новее может не сделать программу без значка в Dock активной,
    /// и тогда её окно осталось бы под другими.
    private func bringToFront(_ window: NSWindow) {
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
        window.orderFrontRegardless()
    }

    /// Показывает вопрос или сообщение поверх остальных окон и ждёт ответа.
    @discardableResult
    private func run(_ alert: NSAlert) -> NSApplication.ModalResponse {
        RunLoop.main.perform(inModes: [.modalPanel]) { [weak self] in self?.bringToFront(alert.window) }
        return alert.runModal()
    }

    /// То же для кода с async: пока человек отвечает, главная очередь свободна.
    @MainActor @discardableResult
    private func ask(_ alert: NSAlert) async -> NSApplication.ModalResponse {
        await withCheckedContinuation { answer in
            fromRunLoop { answer.resume(returning: $0.run(alert)) }
        }
    }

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
            nextUpdateCheck = Date().addingTimeInterval(24 * 3600)
            guard let update = found else {
                model.updateStatus = .upToDate
                if manual { fromRunLoop { $0.showInfo($0.model.strings.updateNone(Updater.currentVersion)) } }
                return
            }
            model.updateStatus = .available(update.version)
            if manual, !(await confirmUpdate(update)) { return }
            model.updateStatus = .downloading(update.version)
            let ready = try await Updater.download(update)
            readyUpdate = ready
            model.updateStatus = .ready(ready.version)
            if manual {
                fromRunLoop { $0.installReadyUpdate() }
            } else if ready.needsPassword {
                notifier.updateReady(ready.version)
            } else if model.remote.isRunning {
                notifier.updateReady(ready.version, reason: model.language.remote.updateWaits)
            }
        } catch {
            nextUpdateCheck = Date().addingTimeInterval(600)
            model.updateStatus = .failed(error.localizedDescription)
            if manual { fromRunLoop { $0.showError($0.model.strings.updateFailed, error.localizedDescription) } }
        }
    }

    @MainActor
    private func confirmUpdate(_ update: Updater.Update) async -> Bool {
        let s = model.strings
        let alert = NSAlert()
        alert.messageText = s.updateAvailable(update.version)
        alert.informativeText = s.updateAskBody
        alert.addButton(withTitle: s.setupInstall)
        alert.addButton(withTitle: s.later)
        alert.addButton(withTitle: s.updateWhatsNew)
        let answer = await ask(alert)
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

    /// Автоматический режим: проверка после каждого запуска, затем раз в день, и установка, когда программой не пользуются.
    func updateAutomatically() {
        guard model.autoUpdate, Demo.current == nil, !model.setupNeeded, !updateInProgress else { return }
        if let ready = readyUpdate {
            let idle = !menuIsOpen && NSApp.modalWindow == nil && window?.isVisible != true && setupWindow?.isVisible != true
                && !model.remote.isShuttingDown
            // После обновления macOS может спросить доступ к токену бота. Если у Mac никого нет, управление бы пропало.
            guard idle, !ready.needsPassword, !model.remote.isRunning else { return }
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
        run(alert)
    }

    /// Предлагает установить программу и службу или восстановить их.
    @objc func offerSetup() {
        if let open = setupWindow, open.isVisible { return bringToFront(open) }
        let view = SetupView(model: model, install: { [weak self] in self?.startInstall() },
                             later: { [weak self] in self?.setupWindow?.close() })
        let content = NSHostingController(rootView: view)
        let w = NSWindow(contentViewController: content)
        w.title = "FishCharge"
        w.styleMask = [.titled, .closable]
        w.isReleasedWhenClosed = false
        w.level = .floating     // «Системные настройки», из которых разрешают первый запуск, не закроют окно
        w.collectionBehavior = [.moveToActiveSpace, .fullScreenAuxiliary]
        w.setContentSize(content.view.fittingSize)      // иначе center() считает по пустому окну
        w.center()
        setupWindow = w
        bringToFront(w)
    }

    /// Пока macOS спрашивает пароль, программа стоит. Окно остаётся на экране, и надпись в нём объясняет, чего ждать.
    private func startInstall() {
        guard !model.installing else { return }
        model.installing = true
        // Надпись должна появиться раньше, чем программа остановится.
        Timer.scheduledTimer(withTimeInterval: 0.2, repeats: false) { [weak self] _ in self?.install() }
    }

    private func install() {
        let s = model.strings
        let outcome = Installer.install(prompt: s.setupPrompt)
        model.installing = false
        switch outcome {
        case .cancelled:
            if let setupWindow { bringToFront(setupWindow) }
        case .failed(let details):
            showError(s.setupFailed, details)
        case .done:
            if Bundle.main.bundlePath != Installer.appPath {
                Installer.relaunchInstalledCopy()
                return
            }
            model.message = nil
            setupWindow?.close()
            openSettings()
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
        guard run(alert) == .alertFirstButtonReturn else { return }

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
        run(alert)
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
        model.remote.tick()
        updateAutomatically()
        let problem = iconProblem
        if model.iconProblem != problem { model.iconProblem = problem }
        replaceSystemIcon()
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
            limitReached: model.limitReached, lowBattery: model.systemLowBattery
        ), description: s.charge(b.percent))
        guard Demo.current == nil else { return }
        notifier.check(b, config: model.config, notifyLimit: model.notifyLimit,
                       notifyLow: model.notifyLow, low: model.lowLevel,
                       adapterHold: adapterHold, nativeHold: model.nativeLimit && model.helper?.holding == true,
                       askAtHalf: model.askAtHalf)
        model.finishFullCharge()        // после уведомления, чтобы оно не пришло второй раз про обычный лимит
    }

    /// Ставит значок в строку меню. Место macOS назначает только новому значку, поэтому при смене места прежний убирается.
    private func showIcon(pinned: Bool) {
        if let statusItem { NSStatusBar.system.removeKeepingPosition(statusItem) }
        statusItem = NSStatusBar.system.statusItem(pinned: pinned)
        statusItem.menu = menu
        iconPinned = pinned
        iconShownAt = Date()
    }

    /// Меняет стандартный значок батареи на свой или возвращает его. Каждое действие выполняется один раз:
    /// если человек потом передвинет значок или включит стандартный сам, программа с ним не спорит до следующего запуска.
    private func replaceSystemIcon() {
        guard Demo.current == nil else { return }
        if iconPinned != model.replaceSystemIcon { showIcon(pinned: model.replaceSystemIcon) }
        // Если своего значка не видно, стандартный остаётся.
        let hide = model.replaceSystemIcon && model.iconProblem == nil
        if systemIconHidden != hide {
            systemIconHidden = hide
            if hide { SystemBatteryIcon.hide() } else { SystemBatteryIcon.restore() }
        }
    }

    /// Почему значка не видно. Скрытая строка меню сюда не относится.
    private var iconProblem: IconProblem? {
        guard Demo.current == nil, let icon = statusItem.button?.window else { return nil }
        // Новый значок сначала стоит под нижним краем экрана. Если он там и остался, его выключили в настройках macOS.
        // Такая настройка появилась в macOS 26, а на macOS 27 это поведение ещё не проверено.
        if icon.screen == nil, icon.frame.maxY <= 0 {
            guard ProcessInfo.processInfo.operatingSystemVersion.majorVersion == 26 else { return nil }
            return Date().timeIntervalSince(iconShownAt) > 4 ? .switchedOff : nil
        }
        // Значок, которому не хватило места, macOS ставит за вырез экрана или за его левый край.
        guard let screen = icon.screen ?? NSScreen.screens.first, icon.frame.midY > screen.frame.midY else { return nil }
        return icon.frame.minX < screen.auxiliaryTopRightArea?.minX ?? screen.frame.minX ? .noRoom : nil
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
        if run(alert) == .alertFirstButtonReturn { model.setLowPower(true) }
    }

    @objc func chooseLimit(_ sender: NSMenuItem) {
        model.setLimit(sender.tag)
    }

    @objc func openSettings() {
        if window == nil {
            let w = NSWindow(contentViewController: NSHostingController(rootView: SettingsView(model: model)))
            w.title = "FishCharge"
            w.styleMask = [.titled, .closable, .resizable]
            w.isReleasedWhenClosed = false
            w.collectionBehavior = [.moveToActiveSpace, .fullScreenAuxiliary]
            // Все разделы видны сразу, если хватает экрана.
            let screen = NSScreen.main?.visibleFrame.height ?? 800
            w.setContentSize(NSSize(width: 440, height: min(900, screen - 60)))
            w.center()
            window = w
        }
        if let window { bringToFront(window) }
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

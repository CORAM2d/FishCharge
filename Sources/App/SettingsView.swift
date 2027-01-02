import SwiftUI

struct SettingsView: View {
    @ObservedObject var model: Model

    private var s: Strings { model.strings }

    private var limit: Binding<Double> {
        Binding(get: { Double(model.config.limit) },
                set: {
                    let v = Int($0.rounded())
                    guard v != model.config.limit else { return }
                    var c = model.config
                    c.limit = v
                    c.full = nil
                    model.config = c
                })
    }

    private var updateButton: String {
        if case .ready(let version) = model.updateStatus { return s.installUpdate(version) }
        return s.checkUpdates
    }

    var body: some View {
        Form {
            if let problem = model.iconProblem { Text(problem.text(s)) }
            Section(s.sectionCharging) {
                Toggle(s.limitCharging, isOn: $model.config.enabled)
                VStack(alignment: .leading) {
                    Text(s.maxCharge(model.config.limit))
                    Slider(value: limit, in: 50...100, step: 5)
                }
                Stepper(s.resumeGap(model.config.resumeGap),
                        value: $model.config.resumeGap, in: 1...20)
                    .disabled(model.nativeLimit)
                Text(model.helperText).font(.callout).foregroundStyle(.secondary)
                if let hint = model.limitHint { Text(hint).font(.callout).foregroundStyle(.secondary) }
            }
            Section(s.sectionPower) {
                Toggle(s.lowPowerMode,
                       isOn: Binding(get: { model.lowPower }, set: { model.setLowPower($0) }))
                Toggle(s.askAtHalf, isOn: $model.askAtHalf)
            }
            EnergySection(meter: model.energy, language: model.language)
            Section(s.sectionNotifications) {
                Toggle(s.notifyLimit, isOn: $model.notifyLimit)
                Toggle(s.notifyLow(model.lowLevel), isOn: $model.notifyLow)
            }
            TelegramSection(link: model.telegram, remote: model.remote, s: s, r: model.language.remote)
            Section(s.sectionGeneral) {
                Picker(selection: $model.language) {
                    ForEach(Language.allCases) { Text($0.name).tag($0) }
                } label: {
                    Label(s.language, systemImage: "globe")
                }
                Toggle(s.openAtLogin,
                       isOn: Binding(get: { model.autostart }, set: { model.setAutostart($0) }))
                Toggle(s.showCharge, isOn: $model.showPercent)
                Toggle(s.classicIcon, isOn: $model.classicIcon)
                Toggle(model.language.menuBar.replace, isOn: $model.replaceSystemIcon)
                Text(model.language.menuBar.replaceHint).font(.callout).foregroundStyle(.secondary)
                LabeledContent(s.version, value: Updater.currentVersion)
            }
            Section(s.sectionUpdates) {
                Picker(s.updateMode, selection: $model.autoUpdate) {
                    Text(s.updateAuto).tag(true)
                    Text(s.updateManual).tag(false)
                }
                Text(model.autoUpdate ? s.updateAutoHint : s.updateManualHint)
                    .font(.callout).foregroundStyle(.secondary)
                Button(updateButton) { model.onCheckUpdates?() }
                if let status = model.updateStatus.text(s) {
                    Text(status).font(.callout).foregroundStyle(.secondary)
                }
            }
            if let message = model.message {
                Text(message.text(s)).foregroundStyle(.red)
            }
            Section(s.sectionService) {
                Button(s.setupItem) { model.onInstall?() }
                Button(s.removeItem, role: .destructive) { model.onUninstall?() }
            }
        }
        .formStyle(.grouped)
        .frame(width: 440)
        .frame(minHeight: 400, idealHeight: 900, maxHeight: .infinity)
    }
}

struct TelegramSection: View {
    @ObservedObject var link: TelegramLink
    @ObservedObject var remote: RemoteControl
    let s: Strings
    let r: RemoteStrings
    @State private var token = ""

    var body: some View {
        Section("Telegram") {
            if let name = link.botName {
                Toggle(s.telegramSend(name), isOn: $link.enabled)
                Button(s.telegramTest) { link.send(s.telegramTestText) }.disabled(!link.enabled)
                Toggle(r.control, isOn: $remote.enabled)
                Text(r.controlHint).font(.callout).foregroundStyle(.secondary)
                if remote.enabled {
                    Toggle(r.stayAwake, isOn: $remote.stayAwake)
                    Text(r.stayAwakeHint).font(.callout).foregroundStyle(.secondary)
                    if let problem = remote.problem {
                        Text(s.error(problem)).font(.callout).foregroundStyle(.red)
                    }
                }
                Button(s.telegramDisconnect, role: .destructive) { link.disconnect() }
            } else {
                Text(s.telegramHint).font(.callout).foregroundStyle(.secondary)
                SecureField(s.telegramToken, text: $token)
                Button(s.telegramConnect) {
                    link.connect(token: token, greeting: s.telegramTestText)
                    token = ""
                }.disabled(token.isEmpty)
            }
            switch link.status {
            case .off, .connected:
                EmptyView()
            case .checking:
                Text(s.telegramChecking).font(.callout).foregroundStyle(.secondary)
            case .waiting(let url):
                Text(s.telegramWaiting).font(.callout).foregroundStyle(.secondary)
                Button(s.telegramOpen) { NSWorkspace.shared.open(url) }
            case .failed(let reason):
                Text(s.error(reason)).font(.callout).foregroundStyle(.red)
            }
        }
    }
}

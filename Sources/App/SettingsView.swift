import SwiftUI

struct SettingsView: View {
    @ObservedObject var model: Model

    private var s: Strings { model.strings }

    private var limit: Binding<Double> {
        Binding(get: { Double(model.config.limit) },
                set: { let v = Int($0.rounded()); if v != model.config.limit { model.config.limit = v } })
    }

    var body: some View {
        Form {
            Section(s.sectionCharging) {
                Toggle(s.limitCharging, isOn: $model.config.enabled)
                VStack(alignment: .leading) {
                    Text(s.maxCharge(model.config.limit))
                    Slider(value: limit, in: 50...100, step: 5)
                }
                Stepper(s.resumeGap(model.config.resumeGap),
                        value: $model.config.resumeGap, in: 1...20)
                Text(model.helperText).font(.callout).foregroundStyle(.secondary)
            }
            Section(s.sectionPower) {
                Toggle(s.lowPowerMode,
                       isOn: Binding(get: { model.lowPower }, set: { model.setLowPower($0) }))
                Toggle(s.askAtHalf, isOn: $model.askAtHalf)
            }
            Section(s.sectionNotifications) {
                Toggle(s.notifyLimit, isOn: $model.notifyLimit)
                Toggle(s.notifyLow(model.lowLevel), isOn: $model.notifyLow)
            }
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
                LabeledContent(s.version, value: Updater.currentVersion)
            }
            Section(s.sectionUpdates) {
                Picker(s.updateMode, selection: $model.autoUpdate) {
                    Text(s.updateAuto).tag(true)
                    Text(s.updateManual).tag(false)
                }
                Text(model.autoUpdate ? s.updateAutoHint : s.updateManualHint)
                    .font(.callout).foregroundStyle(.secondary)
                Button(s.checkUpdates) { model.onCheckUpdates?() }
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

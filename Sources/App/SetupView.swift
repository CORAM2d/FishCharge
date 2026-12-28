import SwiftUI

/// Предложение установить программу и службу. Это обычное окно, а не NSAlert: тот при создании ждёт службу иконок macOS,
/// и если она не отвечает, программа замирает сразу после запуска, не показав ни вопроса, ни значка.
struct SetupView: View {
    @ObservedObject var model: Model
    let install: () -> Void
    let later: () -> Void

    // Иконка читается прямо из файла, без службы иконок.
    private static let icon = Bundle.main.url(forResource: "AppIcon", withExtension: "icns").flatMap { NSImage(contentsOf: $0) }

    var body: some View {
        let s = model.strings
        VStack(spacing: 14) {
            if let icon = Self.icon {
                Image(nsImage: icon).resizable().frame(width: 72, height: 72)
            }
            Text(s.setupTitle(Updater.currentVersion)).font(.headline)
            Text(model.installing ? s.setupWaiting : s.setupBody).font(.callout)
            HStack {
                Button(s.later, action: later).keyboardShortcut(.cancelAction)
                Button(s.setupInstall, action: install).keyboardShortcut(.defaultAction)
            }
            .controlSize(.large)
            .disabled(model.installing)
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .padding(24)
        .frame(width: 320)
    }
}

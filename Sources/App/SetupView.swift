import SwiftUI

/// Предложение установить программу и службу. Это обычное окно, а не NSAlert: тот при создании ждёт службу иконок macOS,
/// и если она не отвечает, программа замирает сразу после запуска, не показав ни вопроса, ни значка.
struct SetupView: View {
    let strings: Strings
    let install: () -> Void
    let later: () -> Void

    // Иконка читается прямо из файла, без службы иконок.
    private static let icon = Bundle.main.url(forResource: "AppIcon", withExtension: "icns").flatMap { NSImage(contentsOf: $0) }

    var body: some View {
        VStack(spacing: 14) {
            if let icon = Self.icon {
                Image(nsImage: icon).resizable().frame(width: 72, height: 72)
            }
            Text(strings.setupTitle(Updater.currentVersion)).font(.headline)
            Text(strings.setupBody).font(.callout)
            HStack {
                Button(strings.later, action: later).keyboardShortcut(.cancelAction)
                Button(strings.setupInstall, action: install).keyboardShortcut(.defaultAction)
            }
            .controlSize(.large)
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .padding(24)
        .frame(width: 320)
    }
}

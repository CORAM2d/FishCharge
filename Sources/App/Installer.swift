import AppKit

// Установка службы из самой программы: системное окно с паролем вместо Терминала.
// Всё, что требует прав администратора, делает Resources/service.sh.
enum Installer {
    enum Outcome {
        case done, cancelled
        case failed(String)
    }

    static let appPath = "/Applications/FishCharge.app"
    private static let label = "local.fishcharge.helper"

    /// Служба не установлена или собрана из других исходников, чем в указанной программе.
    static func serviceDiffers(from app: String) -> Bool {
        let files = FileManager.default
        return !files.fileExists(atPath: "/Library/PrivilegedHelperTools/\(label)")
            || !files.fileExists(atPath: "/Library/LaunchDaemons/\(label).plist")
            || !files.contentsEqual(atPath: app + "/Contents/Resources/service-version",
                                    andPath: Paths.dir + "/service-version")
    }

    /// Нужна установка или обновление: программа не в «Программах» или служба от другой версии.
    static var isNeeded: Bool {
        Bundle.main.bundlePath != appPath || serviceDiffers(from: Bundle.main.bundlePath)
    }

    /// Ставит службу из указанной программы, а саму программу копирует в «Программы».
    static func install(from app: String = Bundle.main.bundlePath, prompt: String) -> Outcome {
        run(app, ["install", app, NSUserName()], prompt: prompt)
    }

    /// Заменяет только программу. Пароль не нужен, служба остаётся прежней.
    static func replaceApp(with app: String) throws {
        _ = try FileManager.default.replaceItemAt(URL(fileURLWithPath: appPath), withItemAt: URL(fileURLWithPath: app))
    }

    static func uninstall(prompt: String) -> Outcome {
        run(Bundle.main.bundlePath, ["uninstall"], prompt: prompt)
    }

    /// Закрывает программу и открывает установленную копию.
    static func relaunchInstalledCopy() {
        // Прежняя версия могла остаться запущенной. Зависшая не закроется по просьбе, и вместо новой macOS снова выбрала бы её.
        let others = NSRunningApplication.runningApplications(withBundleIdentifier: Bundle.main.bundleIdentifier ?? "")
            .filter { $0 != NSRunningApplication.current }
        for other in others { other.terminate() }
        let open = Process()
        open.executableURL = URL(fileURLWithPath: "/bin/sh")
        open.arguments = ["-c", "sleep 2; kill -9 \"$@\" 2>/dev/null; /usr/bin/open \"$0\"", appPath]
            + others.map { String($0.processIdentifier) }
        do {
            try open.run()
            NSApp.terminate(nil)
        } catch {
            NSWorkspace.shared.activateFileViewerSelecting([URL(fileURLWithPath: appPath)])
        }
    }

    private static func run(_ app: String, _ arguments: [String], prompt: String) -> Outcome {
        let script = app + "/Contents/Resources/service.sh"
        let command = (["/bin/bash", script] + arguments).map(shellQuoted).joined(separator: " ")
        let source = "do shell script \(appleScriptQuoted(command)) with prompt \(appleScriptQuoted(prompt)) with administrator privileges"
        var error: NSDictionary?
        guard let appleScript = NSAppleScript(source: source) else { return .failed("NSAppleScript") }
        _ = appleScript.executeAndReturnError(&error)
        guard let error else { return .done }
        if error[NSAppleScript.errorNumber] as? Int == -128 { return .cancelled }   // нажата «Отмена»
        return .failed(error[NSAppleScript.errorMessage] as? String ?? "\(error)")
    }

    private static func shellQuoted(_ s: String) -> String {
        "'" + s.replacingOccurrences(of: "'", with: "'\\''") + "'"
    }

    private static func appleScriptQuoted(_ s: String) -> String {
        "\"" + s.replacingOccurrences(of: "\\", with: "\\\\").replacingOccurrences(of: "\"", with: "\\\"") + "\""
    }
}

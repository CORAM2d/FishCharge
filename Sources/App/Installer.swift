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

    /// Нужна установка или обновление: программа не в «Программах», службы нет или она от другой версии.
    static var isNeeded: Bool {
        let files = FileManager.default
        let bundle = Bundle.main.bundlePath
        return bundle != appPath
            || !files.contentsEqual(atPath: "\(bundle)/Contents/Helpers/\(label)",
                                    andPath: "/Library/PrivilegedHelperTools/\(label)")
            || !files.contentsEqual(atPath: "\(bundle)/Contents/Resources/\(label).plist",
                                    andPath: "/Library/LaunchDaemons/\(label).plist")
    }

    static func install(prompt: String) -> Outcome {
        run(["install", Bundle.main.bundlePath, NSUserName()], prompt: prompt)
    }

    static func uninstall(prompt: String) -> Outcome {
        run(["uninstall"], prompt: prompt)
    }

    /// Закрывает программу и открывает установленную копию.
    static func relaunchInstalledCopy() {
        // Прежняя версия могла остаться запущенной.
        for other in NSRunningApplication.runningApplications(withBundleIdentifier: Bundle.main.bundleIdentifier ?? "")
        where other != NSRunningApplication.current {
            other.terminate()
        }
        let open = Process()
        open.executableURL = URL(fileURLWithPath: "/bin/sh")
        open.arguments = ["-c", "sleep 2; /usr/bin/open \"$0\"", appPath]
        do {
            try open.run()
            NSApp.terminate(nil)
        } catch {
            NSWorkspace.shared.activateFileViewerSelecting([URL(fileURLWithPath: appPath)])
        }
    }

    private static func run(_ arguments: [String], prompt: String) -> Outcome {
        let script = Bundle.main.bundlePath + "/Contents/Resources/service.sh"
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

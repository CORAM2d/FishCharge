import CryptoKit
import Foundation

// Обновления из GitHub Releases. У программы нет подписи Apple Developer, поэтому архив
// сверяется с SHA-256 из ответа GitHub API, а затем проверяются программа и её версия.
enum Updater {
    struct Update {
        let version: String
        let page: URL
        fileprivate let archive: URL
        fileprivate let sha256: String
    }

    /// Скачанная и проверенная программа.
    struct Ready {
        let version: String
        let appPath: String
        var needsPassword: Bool
    }

    struct Failure: LocalizedError {
        let text: String
        init(_ text: String) { self.text = text }
        var errorDescription: String? { text }
    }

    private struct Release: Decodable {
        struct Asset: Decodable {
            let name: String
            let browser_download_url: URL
            let digest: String?
        }
        let tag_name: String
        let html_url: URL
        let assets: [Asset]
    }

    private static let latestURL = URL(string: "https://api.github.com/repos/CORAM2d/FishCharge/releases/latest")!

    static var currentVersion: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "0"
    }

    /// Версии сравниваются по частям как числа: 1.10 новее 1.9.
    static func isNewer(_ a: String, than b: String) -> Bool {
        guard let x = parts(a), let y = parts(b) else { return false }
        for i in 0..<max(x.count, y.count) {
            let p = i < x.count ? x[i] : 0, q = i < y.count ? y[i] : 0
            if p != q { return p > q }
        }
        return false
    }

    private static func parts(_ version: String) -> [Int]? {
        let pieces = version.split(separator: ".", omittingEmptySubsequences: false)
        let numbers = pieces.compactMap { UInt16($0) }.map { Int($0) }
        return numbers.count == pieces.count ? numbers : nil
    }

    /// Новая версия или nil, если установлена последняя.
    static func latest() async throws -> Update? {
        var request = URLRequest(url: latestURL, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 30)
        request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        let (data, response) = try await URLSession.shared.data(for: request)
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        if status == 404 { return nil }     // релизов ещё нет
        guard status == 200 else { throw Failure("GitHub: HTTP \(status)") }

        let release = try JSONDecoder().decode(Release.self, from: data)
        let version = release.tag_name.hasPrefix("v") ? String(release.tag_name.dropFirst()) : release.tag_name
        guard isNewer(version, than: currentVersion) else { return nil }

        let name = "FishCharge-\(version).zip"
        guard let asset = release.assets.first(where: { $0.name == name }) else { throw Failure("\(name): not found") }
        guard asset.browser_download_url.scheme == "https", asset.browser_download_url.host == "github.com" else {
            throw Failure("\(name): unexpected address")
        }
        guard let digest = asset.digest?.lowercased(), digest.hasPrefix("sha256:") else {
            throw Failure("\(name): no SHA-256")
        }
        return Update(version: version, page: release.html_url, archive: asset.browser_download_url,
                      sha256: String(digest.dropFirst("sha256:".count)))
    }

    /// Скачивает, проверяет и распаковывает. При любом несовпадении ничего не устанавливается.
    static func download(_ update: Update) async throws -> Ready {
        let (file, response) = try await URLSession.shared.download(from: update.archive)
        defer { try? FileManager.default.removeItem(at: file) }
        guard (response as? HTTPURLResponse)?.statusCode == 200 else { throw Failure("GitHub: download failed") }

        let hash = SHA256.hash(data: try Data(contentsOf: file)).map { String(format: "%02x", $0) }.joined()
        guard hash == update.sha256 else { throw Failure("SHA-256 mismatch") }

        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("FishCharge-update")
        try? FileManager.default.removeItem(at: folder)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try run("/usr/bin/ditto", ["-x", "-k", file.path, folder.path])

        let app = folder.appendingPathComponent("FishCharge.app").path
        let info = NSDictionary(contentsOfFile: app + "/Contents/Info.plist")
        guard info?["CFBundleIdentifier"] as? String == "local.fishcharge.app",
              info?["CFBundleShortVersionString"] as? String == update.version else {
            throw Failure("Unexpected app in the archive")
        }
        try run("/usr/bin/codesign", ["--verify", "--deep", "--strict", app])
        return Ready(version: update.version, appPath: app, needsPassword: Installer.serviceDiffers(from: app))
    }

    private static func run(_ tool: String, _ arguments: [String]) throws {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: tool)
        process.arguments = arguments
        try process.run()
        process.waitUntilExit()
        guard process.terminationStatus == 0 else {
            throw Failure("\((tool as NSString).lastPathComponent): \(process.terminationStatus)")
        }
    }
}

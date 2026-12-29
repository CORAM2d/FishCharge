import AppKit
import Security

// Связь с Telegram через собственного бота пользователя: копии уведомлений и команды (RemoteControl.swift).
// Токен бота хранится только в Связке ключей и не попадает ни в журналы, ни в тексты ошибок.
enum Telegram {
    struct Failure: LocalizedError {
        let text: String
        let code: Int?
        init(_ text: String, code: Int? = nil) {
            self.text = text
            self.code = code
        }
        var errorDescription: String? { text }
    }

    struct User: Decodable {
        let username: String?
    }

    struct Update: Decodable {
        struct Message: Decodable {
            struct Chat: Decodable {
                let id: Int64
                let type: String
            }
            let message_id: Int64
            let date: Int64
            let chat: Chat
            let text: String?
        }
        /// Нажатие кнопки под сообщением. Времени нажатия Telegram не сообщает.
        struct Press: Decodable {
            struct Person: Decodable { let id: Int64 }
            let id: String
            let from: Person
            let message: Message?
            let data: String?
        }
        let update_id: Int64
        let message: Message?
        let callback_query: Press?
    }

    private struct Sent: Decodable { let message_id: Int64 }

    private struct Reply<Result: Decodable>: Decodable {
        let ok: Bool
        let result: Result?
        let description: String?
        let error_code: Int?
    }

    private struct Ignored: Decodable {
        init(from decoder: Decoder) throws {}
    }

    static var server = "https://api.telegram.org"     // в проверках подменяется локальным сервером

    private static let session: URLSession = {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.timeoutIntervalForRequest = 40
        return URLSession(configuration: configuration)
    }()

    static func looksValid(_ token: String) -> Bool {
        token.range(of: "^[0-9]+:[A-Za-z0-9_-]{20,}$", options: .regularExpression) != nil
    }

    /// Имя бота. Заодно проверяет токен.
    static func botName(token: String) async throws -> String {
        let user: User = try await call("getMe", token: token, [:])
        guard let name = user.username else { throw Failure("getMe") }
        return name
    }

    static func updates(token: String, offset: Int64, wait: Int = 20) async throws -> [Update] {
        try await call("getUpdates", token: token, ["offset": offset, "timeout": wait, "allowed_updates": ["message"]])
    }

    /// Команды и нажатия кнопок, а также время на сервере: по нему видно возраст команды, даже если часы Mac неточны.
    static func commands(token: String, offset: Int64, wait: Int) async throws -> (updates: [Update], now: Date) {
        let (updates, now): ([Update], Date?) = try await request("getUpdates", token: token, [
            "offset": offset, "timeout": wait, "allowed_updates": ["message", "callback_query"]
        ])
        return (updates, now ?? Date())
    }

    /// Возвращает номер сообщения, чтобы его можно было изменить.
    @discardableResult
    static func send(_ text: String, token: String, chat: Int64, markup: [String: Any]? = nil) async throws -> Int64 {
        var body: [String: Any] = ["chat_id": chat, "text": text]
        body["reply_markup"] = markup
        let sent: Sent = try await call("sendMessage", token: token, body)
        return sent.message_id
    }

    /// Остальные методы, ответ которых не нужен.
    static func perform(_ method: String, token: String, _ body: [String: Any]) async throws {
        let _: Ignored = try await call(method, token: token, body)
    }

    private static func call<Result: Decodable>(_ method: String, token: String, _ body: [String: Any]) async throws -> Result {
        try await request(method, token: token, body).0
    }

    private static func request<Result: Decodable>(_ method: String, token: String,
                                                   _ body: [String: Any]) async throws -> (Result, Date?) {
        guard looksValid(token), let url = URL(string: "\(server)/bot\(token)/\(method)") else {
            throw Failure("Bot token")
        }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        let (data, response) = try await session.data(for: request)
        guard let reply = try? JSONDecoder().decode(Reply<Result>.self, from: data) else { throw Failure("Telegram: \(method)") }
        guard reply.ok, let result = reply.result else { throw Failure("Telegram: " + (reply.description ?? method), code: reply.error_code) }
        let date = (response as? HTTPURLResponse)?.value(forHTTPHeaderField: "Date").flatMap(httpDate.date(from:))
        return (result, date)
    }

    private static let httpDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(identifier: "GMT")
        formatter.dateFormat = "EEE, dd MMM yyyy HH:mm:ss zzz"
        return formatter
    }()

    // MARK: Связка ключей

    private static let item: [String: Any] = [
        kSecClass as String: kSecClassGenericPassword,
        kSecAttrService as String: "local.fishcharge.telegram",
        kSecAttrAccount as String: "bot-token"
    ]

    static func saveToken(_ token: String) throws {
        deleteToken()
        var query = item
        query[kSecAttrLabel as String] = "FishCharge Telegram"
        query[kSecValueData as String] = Data(token.utf8)
        let status = SecItemAdd(query as CFDictionary, nil)
        guard status == errSecSuccess else { throw keychainFailure(status) }
    }

    /// Может показать окно macOS с вопросом о доступе, поэтому не вызывается из главного потока.
    static func loadToken() throws -> String {
        var query = item
        query[kSecReturnData as String] = true
        var found: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &found)
        guard status == errSecSuccess, let data = found as? Data, let token = String(data: data, encoding: .utf8) else {
            throw keychainFailure(status)
        }
        return token
    }

    static func deleteToken() {
        SecItemDelete(item as CFDictionary)
    }

    private static func keychainFailure(_ status: OSStatus) -> Failure {
        Failure(SecCopyErrorMessageString(status, nil) as String? ?? "Keychain \(status)")
    }
}

/// Подключение бота и отправка. Все изменения состояния происходят в главном потоке.
final class TelegramLink: ObservableObject {
    enum Status {
        case off, checking, connected
        case waiting(URL)
        case failed(String)
    }

    @Published private(set) var status = Status.off
    @Published private(set) var botName: String?
    @Published var enabled = UserDefaults.standard.object(forKey: "telegramOn") as? Bool ?? true {
        didSet { UserDefaults.standard.set(enabled, forKey: "telegramOn") }
    }

    struct Access: Equatable {
        let token: String
        let chat: Int64
    }

    /// Бот и чат, с которым он связан. Есть, только пока подключение работает.
    var access: Access? {
        guard let token, let chat else { return nil }
        return Access(token: token, chat: chat)
    }
    var onAccess: (() -> Void)?     // бота подключили или отключили

    private var token: String?
    private var chat: Int64?
    private var connecting: Task<Void, Never>?

    /// Читает сохранённое подключение. После обновления программы macOS может один раз спросить доступ к Связке ключей.
    func restore() {
        let defaults = UserDefaults.standard
        guard Demo.current == nil, let name = defaults.string(forKey: "telegramBot"),
              let saved = defaults.object(forKey: "telegramChat") as? Int64 else { return }
        botName = name
        chat = saved
        status = .connected
        Task { @MainActor in
            let result = await Task.detached { Result { try Telegram.loadToken() } }.value
            switch result {
            case .success(let value):
                token = value
                onAccess?()
            case .failure(let error): status = .failed(error.localizedDescription)
            }
        }
    }

    /// Проверяет токен, открывает бота со случайным кодом и ждёт этот код. Так подключится только сам пользователь.
    func connect(token typed: String, greeting: String) {
        connecting?.cancel()
        let candidate = typed.trimmingCharacters(in: .whitespacesAndNewlines)
        status = .checking
        connecting = Task { @MainActor in
            do {
                let name = try await Telegram.botName(token: candidate)
                let code = UUID().uuidString.replacingOccurrences(of: "-", with: "")
                guard let link = URL(string: "https://t.me/\(name)?start=\(code)") else { throw Telegram.Failure("t.me") }
                try Task.checkCancellation()
                status = .waiting(link)
                NSWorkspace.shared.open(link)

                let found = try await waitForStart(code: code, token: candidate)
                try Telegram.saveToken(candidate)
                token = candidate
                chat = found
                botName = name
                UserDefaults.standard.set(name, forKey: "telegramBot")
                UserDefaults.standard.set(found, forKey: "telegramChat")
                enabled = true
                status = .connected
                onAccess?()
                try await Telegram.send(greeting, token: candidate, chat: found)
            } catch {
                if !Task.isCancelled { status = .failed(error.localizedDescription) }
            }
        }
    }

    private func waitForStart(code: String, token: String) async throws -> Int64 {
        let deadline = Date().addingTimeInterval(300)
        var offset: Int64 = 0
        while Date() < deadline {
            try Task.checkCancellation()
            for update in try await Telegram.updates(token: token, offset: offset) {
                offset = max(offset, update.update_id + 1)
                if let message = update.message, message.chat.type == "private", message.text == "/start \(code)" {
                    _ = try? await Telegram.updates(token: token, offset: offset, wait: 0)
                    return message.chat.id
                }
            }
        }
        throw Telegram.Failure("Telegram: timeout")
    }

    func disconnect() {
        connecting?.cancel()
        Telegram.deleteToken()
        token = nil
        chat = nil
        botName = nil
        for key in ["telegramBot", "telegramChat"] { UserDefaults.standard.removeObject(forKey: key) }
        status = .off
        onAccess?()
    }

    /// Отправляет в фоне. Если сети нет, пробует ещё дважды.
    func send(_ text: String) {
        guard enabled, let token, let chat else { return }
        Task { @MainActor in
            for attempt in 0..<3 {
                do {
                    try await Telegram.send(text, token: token, chat: chat)
                    if case .failed = status { status = .connected }
                    return
                } catch {
                    if attempt == 2 { status = .failed(error.localizedDescription) }
                    else { try? await Task.sleep(nanoseconds: 20_000_000_000) }
                }
            }
        }
    }
}

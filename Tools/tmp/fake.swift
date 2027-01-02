import Foundation
import IOKit
// Условный SMC вместо ядра: те же команды 9 (размер), 5 (чтение), 6 (запись) и то же размещение полей.
// FAKE="CHTE:4:rw,CHIE:1:rw,CH0B:0:rw,bfF0:1:no" — ключ, размер, доступ (rw, ro, no).
enum Fake {
    struct Key { var bytes: [UInt8]; var access: String }
    static let dir = ProcessInfo.processInfo.environment["FAKE_DIR"]!
    static var keys: [String: Key] = {
        var all: [String: Key] = [:]
        for part in ProcessInfo.processInfo.environment["FAKE"]!.split(separator: ",") {
            let f = part.split(separator: ":").map(String.init)
            all[f[0]] = Key(bytes: [UInt8](repeating: 0, count: Int(f[1])!), access: f[2])
        }
        return all
    }()
    static func save() {
        let text = keys.sorted { $0.key < $1.key }.filter { !$0.value.bytes.isEmpty }
            .map { "\($0.key)=" + $0.value.bytes.map { String(format: "%02x", $0) }.joined() }.joined(separator: " ")
        try? text.write(toFile: dir + "/keys", atomically: true, encoding: .utf8)
    }
    static func note(_ text: String) {
        let old = (try? String(contentsOfFile: dir + "/log", encoding: .utf8)) ?? ""
        try? (old + text + "\n").write(toFile: dir + "/log", atomically: true, encoding: .utf8)
    }
    static func call(_ c: io_connect_t, _ selector: UInt32, _ input: inout [UInt8], _ n: Int, _ output: inout [UInt8], _ size: inout Int) -> kern_return_t {
        guard selector == 2, n == 80, size == 80 else { return kIOReturnBadArgument }
        let name = String(decoding: [input[3], input[2], input[1], input[0]], as: UTF8.self)
        guard let key = keys[name] else { output[40] = 0x84; return kIOReturnSuccess }
        if key.access == "no" { return kIOReturnNotPrivileged }
        switch input[42] {
        case 9: output[28] = UInt8(key.bytes.count)
        case 5:
            guard Int(input[28]) == key.bytes.count, !key.bytes.isEmpty else { output[40] = 0x87; return kIOReturnSuccess }
            output.replaceSubrange(48..<48 + key.bytes.count, with: key.bytes)
        case 6:
            guard key.access == "rw" else { return kIOReturnNotPrivileged }
            guard Int(input[28]) == key.bytes.count, !key.bytes.isEmpty else { output[40] = 0x87; return kIOReturnSuccess }
            keys[name]!.bytes = Array(input[48..<48 + key.bytes.count]); save(); note("\(name)=\(input[48])")
        default: return kIOReturnUnsupported
        }
        return kIOReturnSuccess
    }
}

/// Условный агент macOS. Состояние лежит в файле agent: "лимит состояние". NATIVE задаёт поведение.
final class FakeAgent: LimitAgent {
    let kind = ProcessInfo.processInfo.environment["NATIVE"] ?? "none"
    private var path: String { Fake.dir + "/agent" }
    private func put(_ limit: Int, _ state: Int) { Fake.note("agent \(limit) \(state)"); try? "\(limit) \(state)".write(toFile: path, atomically: true, encoding: .utf8) }
    init?() { if kind == "none" { return nil } }
    var isSupported: Bool { kind != "unsupported" }
    func read() -> (limit: Int, state: Int)? {
        if kind == "hang" { sleep(1000) }
        let n = (try? String(contentsOfFile: path, encoding: .utf8))?.split(whereSeparator: \.isWhitespace).compactMap { Int($0) } ?? [100, 0]
        return (n[0], n[1])
    }
    func set(_ limit: Int) -> Bool {
        if kind == "refuses" { return false }
        if (kind == "ignores" || kind == "prefs"), limit != 80 { return true }      // успех без изменений, как на M5 с macOS 27.0.1
        put(limit, limit == 100 ? 0 : 1); return true
    }
    func setThroughPreferences(_ limit: Int) -> Bool { guard kind == "prefs" else { return false }; put(limit, 1); return true }
    func disable() -> Bool { put(100, 0); return true }
}

import Foundation
import IOKit

// Обращение к SMC. Структура запроса занимает 80 байт, поля заданы смещениями:
// 0 key, 28 dataSize, 40 result, 42 command, 48 bytes[32].
final class SMC {
    private var connection: io_connect_t = 0

    init?() {
        let service = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("AppleSMC"))
        guard service != 0 else { return nil }
        defer { IOObjectRelease(service) }
        guard IOServiceOpen(service, mach_task_self_, 0, &connection) == kIOReturnSuccess else { return nil }
    }

    private func call(_ input: [UInt8]) -> [UInt8]? {
        var input = input
        var output = [UInt8](repeating: 0, count: 80)
        var size = 80
        let result = IOConnectCallStructMethod(connection, 2, &input, 80, &output, &size)
        guard result == kIOReturnSuccess, output[40] == 0 else { return nil }
        return output
    }

    private func request(_ key: String, command: UInt8, size: Int = 0) -> [UInt8] {
        var buffer = [UInt8](repeating: 0, count: 80)
        let code = key.utf8.reduce(UInt32(0)) { ($0 << 8) | UInt32($1) }
        for i in 0..<4 {
            buffer[i] = UInt8((code >> (8 * i)) & 0xff)
            buffer[28 + i] = UInt8((UInt32(size) >> (8 * i)) & 0xff)
        }
        buffer[42] = command
        return buffer
    }

    /// Размер ключа; 0, если ключа нет или он пустая заглушка.
    func size(of key: String) -> Int {
        guard let out = call(request(key, command: 9)) else { return 0 }
        let n = (0..<4).reduce(0) { $0 | (Int(out[28 + $1]) << (8 * $1)) }
        return n <= 32 ? n : 0
    }

    func read(_ key: String) -> [UInt8]? {
        let n = size(of: key)
        guard n > 0, let out = call(request(key, command: 5, size: n)) else { return nil }
        return Array(out[48..<48 + n])
    }

    /// Пишет значение (первый байт, остальные нули), только если оно отличается.
    func write(_ key: String, _ value: UInt8) -> Bool {
        let n = size(of: key)
        guard n > 0 else { return false }
        var bytes = [UInt8](repeating: 0, count: n)
        bytes[0] = value
        if read(key) == bytes { return true }
        var input = request(key, command: 6, size: n)
        input.replaceSubrange(48..<48 + n, with: bytes)
        return call(input) != nil
    }
}

import AppKit
import IOKit.pwr_mgt

/// Действия с самим Mac: блокировка, экран, сон и выключение.
enum MacControl {
    /// Официальной функции блокировки для программ у Apple нет, это внутренняя функция macOS.
    /// Она ищется во время работы: если Apple её уберёт, перестанет работать только блокировка.
    static func lock() async -> Bool {
        if MacInfo.locked { return true }
        typealias Lock = @convention(c) () -> Int32
        guard let library = dlopen("/System/Library/PrivateFrameworks/login.framework/Versions/Current/login", RTLD_LAZY),
              let symbol = dlsym(library, "SACLockScreenImmediate") else { return false }
        _ = unsafeBitCast(symbol, to: Lock.self)()
        return await wait(5) { MacInfo.locked }
    }

    static func displayOff() async -> Bool {
        _ = await Task.detached { MacInfo.output("/usr/bin/pmset", ["displaysleepnow"]) }.value
        return await wait(6) { MacInfo.displayAsleep }
    }

    /// Для macOS это то же, что движение мыши: экран загорается, но блокировка остаётся.
    static func displayOn() async -> Bool {
        var id = IOPMAssertionID(0)
        IOPMAssertionDeclareUserActivity("FishCharge: Telegram" as CFString, kIOPMUserActiveLocal, &id)
        return await wait(6) { !MacInfo.displayAsleep }
    }

    /// Обычное выключение, как из меню Apple: программы закрываются сами и могут его остановить.
    static func shutDown() async throws {
        try await Task.detached {
            let event = NSAppleEventDescriptor(
                eventClass: AEEventClass(kCoreEventClass), eventID: AEEventID(kAEShutDown),
                targetDescriptor: NSAppleEventDescriptor(bundleIdentifier: "com.apple.loginwindow"),
                returnID: AEReturnID(kAutoGenerateReturnID), transactionID: AETransactionID(kAnyTransactionID))
            _ = try event.sendEvent(options: .noReply, timeout: 10)
        }.value
    }

    private static func wait(_ seconds: Double, for condition: () -> Bool) async -> Bool {
        let deadline = Date().addingTimeInterval(seconds)
        while Date() < deadline {
            if condition() { return true }
            try? await Task.sleep(nanoseconds: 250_000_000)
        }
        return condition()
    }
}

/// Просит macOS не засыпать самой. Крышка и команда «Режим сна» по-прежнему усыпляют Mac.
final class StayAwake {
    private var id = IOPMAssertionID(0)

    var on = false {
        didSet {
            guard on != oldValue else { return }
            if on {
                let result = IOPMAssertionCreateWithName(kIOPMAssertPreventUserIdleSystemSleep as CFString,
                                                         IOPMAssertionLevel(kIOPMAssertionLevelOn),
                                                         "FishCharge: Telegram" as CFString, &id)
                if result != kIOReturnSuccess { on = false }
            } else {
                IOPMAssertionRelease(id)
            }
        }
    }
}

import AppKit
import IOKit.ps
import IOKit.pwr_mgt

/// Сведения о Mac для ответа в Telegram.
enum MacInfo {
    static var name: String { Host.current().localizedName ?? "Mac" }

    static var locked: Bool {
        (CGSessionCopyCurrentDictionary() as? [String: Any])?["CGSSessionScreenIsLocked"] as? Bool ?? false
    }

    static var displayAsleep: Bool { CGDisplayIsAsleep(CGMainDisplayID()) != 0 }

    static var lidClosed: Bool {
        let service = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("IOPMrootDomain"))
        guard service != 0 else { return false }
        defer { IOObjectRelease(service) }
        return IORegistryEntryCreateCFProperty(service, "AppleClamshellState" as CFString, kCFAllocatorDefault, 0)?
            .takeRetainedValue() as? Bool ?? false
    }

    /// Сколько секунд не трогали клавиатуру, мышь и трекпад.
    static var idle: TimeInterval {
        guard let any = CGEventType(rawValue: ~0) else { return 0 }
        return CGEventSource.secondsSinceLastEventType(.hidSystemState, eventType: any)
    }

    /// На сколько хватит батареи; nil, пока macOS это считает.
    static var timeLeft: TimeInterval? {
        let estimate = IOPSGetTimeRemainingEstimate()
        return estimate > 0 ? estimate : nil
    }

    // MARK: батарея

    struct Battery {
        var celsius: Double?
        var capacity: Int?      // процент ёмкости новой батареи
        var cycles: Int?
        var adapterWatts: Int?
        var chargingWatts: Double?
    }

    static func batteryDetails() -> Battery {
        let all = PowerSensor.batteryProperties()
        let inner = all["BatteryData"] as? [String: Any] ?? [:]
        func number(_ key: String) -> Double? { ((all[key] ?? inner[key]) as? NSNumber)?.doubleValue }

        var battery = Battery()
        if let value = number("Temperature").map({ $0 / 100 }), value > 0, value < 90 { battery.celsius = value }
        if let design = number("DesignCapacity"), design > 0,
           let now = number("NominalChargeCapacity") ?? number("AppleRawMaxCapacity"), now > 0 {
            battery.capacity = min(100, Int((now / design * 100).rounded()))
        }
        battery.cycles = number("CycleCount").map { Int($0) }
        if let adapter = IOPSCopyExternalPowerAdapterDetails()?.takeRetainedValue() as? [String: Any],
           let watts = adapter[kIOPSPowerAdapterWattsKey] as? Int, watts > 0 {
            battery.adapterWatts = watts
        }
        if let volts = number("Voltage"), let amperage = all["Amperage"] as? NSNumber {
            // Ток зарядки положительный, ток разряда отрицательный, иногда записан как беззнаковое число.
            let watts = volts * Double(Int64(truncatingIfNeeded: amperage.uint64Value)) / 1_000_000
            if watts >= 0.5, watts < 300 { battery.chargingWatts = watts }
        }
        return battery
    }

    // MARK: память и диск

    /// Занятая память в байтах, как её считает «Мониторинг системы».
    static func usedMemory() -> UInt64? {
        var stats = vm_statistics64()
        var count = mach_msg_type_number_t(MemoryLayout<vm_statistics64>.stride / MemoryLayout<integer_t>.stride)
        let result = withUnsafeMutablePointer(to: &stats) { pointer in
            pointer.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                host_statistics64(mach_host_self(), HOST_VM_INFO64, $0, &count)
            }
        }
        guard result == KERN_SUCCESS else { return nil }
        let apps = UInt64(stats.internal_page_count) - min(UInt64(stats.purgeable_count), UInt64(stats.internal_page_count))
        return (apps + UInt64(stats.wire_count) + UInt64(stats.compressor_page_count)) * UInt64(getpagesize())
    }

    /// macOS считает, что памяти не хватает.
    static var memoryIsTight: Bool {
        var level: Int32 = 1
        var size = MemoryLayout<Int32>.size
        guard sysctlbyname("kern.memorystatus_vm_pressure_level", &level, &size, nil, 0) == 0 else { return false }
        return level > 1
    }

    static func disk() -> (free: Int64, total: Int64)? {
        let keys: Set<URLResourceKey> = [.volumeAvailableCapacityForImportantUsageKey, .volumeTotalCapacityKey]
        guard let values = try? FileManager.default.homeDirectoryForCurrentUser.resourceValues(forKeys: keys),
              let free = values.volumeAvailableCapacityForImportantUsage, let total = values.volumeTotalCapacity else { return nil }
        return (free, Int64(total))
    }

    // MARK: программы

    struct Usage {
        var name: String
        var cpu: Double     // 100 — одно полностью занятое ядро
        var energy: Double  // относительная оценка macOS
    }

    struct Load {
        var cpu: Double?    // весь процессор, 0…100
        var programs: [Usage]
    }

    /// Нагрузка за две секунды. Команда top видит и системные процессы, программе они недоступны.
    static func load() -> Load {
        let text = output("/usr/bin/top", ["-l", "2", "-s", "2", "-stats", "pid,cpu,power,command"]) ?? ""
        return parse(top: text) { pid, command in command == "top" ? nil : program(pid) ?? command }
    }

    /// Разбирает второй, последний снимок top: в первом нагрузка ещё не посчитана.
    static func parse(top text: String, name: (pid_t, String) -> String?) -> Load {
        var load = Load(cpu: nil, programs: [])
        var sums: [String: Usage] = [:]
        var inTable = false
        for line in text.split(separator: "\n") {
            if line.hasPrefix("Processes:") {
                inTable = false
                sums = [:]
            } else if line.hasPrefix("CPU usage:") {
                let idle = line.split(separator: ",").last?.split(separator: "%").first
                load.cpu = idle.flatMap { Double($0.trimmingCharacters(in: .whitespaces)) }.map { max(0, 100 - $0) }
            } else if line.hasPrefix("PID") {
                inTable = true
            } else if inTable {
                let parts = line.split(separator: " ", maxSplits: 3, omittingEmptySubsequences: true)
                guard parts.count == 4, let pid = pid_t(parts[0].filter(\.isNumber)),
                      let cpu = Double(parts[1]), let energy = Double(parts[2]), cpu > 0 || energy > 0,
                      let name = name(pid, parts[3].trimmingCharacters(in: .whitespaces)) else { continue }
                sums[name, default: Usage(name: name, cpu: 0, energy: 0)].cpu += cpu
                sums[name]?.energy += energy
            }
        }
        load.programs = Array(sums.values)
        return load
    }

    /// Те, кто больше всего расходует энергии, и те, кто больше всего занимает процессор.
    static func heaviest(_ programs: [Usage], count: Int = 4) -> [Usage] {
        let visible = programs.filter { $0.cpu >= 0.5 || $0.energy >= 0.5 }
        let byEnergy = visible.sorted { ($0.energy, $0.cpu) > ($1.energy, $1.cpu) }
        let byCPU = visible.sorted { ($0.cpu, $0.energy) > ($1.cpu, $1.energy) }
        let chosen = Set((byEnergy.prefix(count) + byCPU.prefix(count)).map(\.name))
        return byEnergy.filter { chosen.contains($0.name) }
    }

    /// Программы, которые держат Mac или его экран включёнными.
    static func keepingAwake() -> [String] {
        var found: Unmanaged<CFDictionary>?
        guard IOPMCopyAssertionsByProcess(&found) == kIOReturnSuccess,
              let all = found?.takeRetainedValue() as? [NSNumber: [[String: Any]]] else { return [] }
        let kinds: Set = ["PreventUserIdleSystemSleep", "PreventSystemSleep", "NoIdleSleepAssertion",
                          "PreventUserIdleDisplaySleep", "NoDisplaySleepAssertion"]
        var names: Set<String> = []
        for (pid, assertions) in all {
            for assertion in assertions {
                guard let kind = assertion["AssertType"] as? String, kinds.contains(kind),
                      (assertion["AssertLevel"] as? NSNumber)?.intValue ?? 255 > 0 else { continue }
                // Служба звука и подобные действуют по просьбе программы.
                let owner = (assertion["AssertionOnBehalfOfPID"] as? NSNumber) ?? pid
                // powerd держит Mac включённым, пока горит экран. Это обычное поведение.
                guard let name = program(owner.int32Value), name != "powerd" else { continue }
                names.insert(name)
            }
        }
        return names.sorted()
    }

    /// Открытые программы, та, с которой работают, первая.
    static func openPrograms() -> [String] {
        let front = NSWorkspace.shared.frontmostApplication
        return NSWorkspace.shared.runningApplications
            .filter { $0.activationPolicy == .regular }
            .sorted { ($0 == front ? 0 : 1, $0.localizedName ?? "") < ($1 == front ? 0 : 1, $1.localizedName ?? "") }
            .compactMap(\.localizedName)
    }

    private typealias Responsible = @convention(c) (pid_t) -> pid_t
    /// Внутренняя функция macOS: какой программе принадлежит вспомогательный процесс, например вкладка Safari.
    private static let responsible: Responsible? = {
        guard let symbol = dlsym(UnsafeMutableRawPointer(bitPattern: -2), "responsibility_get_pid_responsible_for_pid") else { return nil }
        return unsafeBitCast(symbol, to: Responsible.self)
    }()

    /// Название программы, которой принадлежит процесс.
    static func program(_ pid: pid_t) -> String? {
        let parent = responsible?(pid) ?? pid
        let owner = parent > 0 ? parent : pid
        guard let path = path(of: owner) ?? path(of: pid) else { return nil }
        let parts = path.split(separator: "/")
        guard let app = parts.first(where: { $0.hasSuffix(".app") }) else { return parts.last.map(String.init) }
        if parts.last(where: { $0.hasSuffix(".app") }) == app,
           let name = NSRunningApplication(processIdentifier: owner)?.localizedName { return name }
        return String(app.dropLast(4))
    }

    private static func path(of pid: pid_t) -> String? {
        var buffer = [CChar](repeating: 0, count: 4096)
        guard proc_pidpath(pid, &buffer, UInt32(buffer.count)) > 0 else { return nil }
        return String(cString: buffer)
    }

    // MARK: команды macOS

    /// Вывод системной команды. Не вызывается из главного потока.
    static func output(_ tool: String, _ arguments: [String]) -> String? {
        let process = Process()
        let pipe = Pipe()
        process.executableURL = URL(fileURLWithPath: tool)
        process.arguments = arguments
        process.standardOutput = pipe
        process.standardError = FileHandle.nullDevice
        guard (try? process.run()) != nil else { return nil }
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        return String(decoding: data, as: UTF8.self)
    }
}

/// Как давно Mac работает от сети или от батареи и как давно горит или погас экран.
final class MacHistory {
    struct Span {
        var on: Bool
        var since: Date
        var exact: Bool     // false: началось не позже этого времени, точнее неизвестно

        mutating func update(_ now: Bool, exact: Bool = true) {
            if now != on { self = Span(on: now, since: Date(), exact: exact) }
        }
    }

    private(set) var mains: Span?       // on: питание от сети
    private(set) var display = Span(on: !MacInfo.displayAsleep, since: Date(), exact: false)
    var onDisplayWake: (() -> Void)?
    private var observers: [NSObjectProtocol] = []
    private var lastNote = Date()

    func start() {
        guard observers.isEmpty else { return }
        let center = NSWorkspace.shared.notificationCenter
        observers = [
            center.addObserver(forName: NSWorkspace.screensDidSleepNotification, object: nil, queue: .main) { [weak self] _ in
                self?.display.update(false)
            },
            center.addObserver(forName: NSWorkspace.screensDidWakeNotification, object: nil, queue: .main) { [weak self] _ in
                self?.display.update(true)
                self?.onDisplayWake?()
            }
        ]
        Task { @MainActor [weak self] in await self?.readLog() }
    }

    func note(onAC: Bool) {
        // Если программа долго стояла, Mac спал, и кабель могли отключить когда угодно за это время.
        let slept = Date().timeIntervalSince(lastNote) > 60
        lastNote = Date()
        if mains == nil { mains = Span(on: onAC, since: Date(), exact: false) }
        mains?.update(onAC, exact: !slept)
    }

    var isExact: Bool { display.exact && mains?.exact != false }

    /// Что было до запуска программы и во сне, знает журнал питания macOS. Он большой, поэтому читается
    /// только по необходимости и не в главном потоке.
    @MainActor
    func readLog() async {
        let past = await Task.detached(priority: .utility) {
            let command = "/usr/bin/pmset -g log | /usr/bin/grep -E 'Display is turned (on|off)|Using (AC|Batt|BATT)'"
            return Self.parse(log: MacInfo.output("/bin/sh", ["-c", command]) ?? "")
        }.value
        if let known = past.mains, let now = mains, !now.exact, known.on == now.on { mains = known }
        if let known = past.display, known.on == display.on ? !display.exact : known.since > display.since { display = known }
    }

    static func parse(log: String) -> (mains: Span?, display: Span?) {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss Z"
        var mains: Span?, display: Span?

        func note(_ on: Bool, _ line: Substring, in span: inout Span?, isChange: Bool = false) {
            guard span?.on != on, let date = formatter.date(from: String(line.prefix(25))) else { return }
            // Первая запись о питании говорит только о том, что к этому времени так уже было.
            span = Span(on: on, since: date, exact: isChange || span != nil)
        }
        for line in log.split(separator: "\n") {
            if line.contains("Display is turned on") { note(true, line, in: &display, isChange: true) }
            else if line.contains("Display is turned off") { note(false, line, in: &display, isChange: true) }
            if line.contains("Using AC") { note(true, line, in: &mains) }
            else if line.contains("Using Batt") || line.contains("Using BATT") { note(false, line, in: &mains) }
        }
        return (mains, display)
    }
}

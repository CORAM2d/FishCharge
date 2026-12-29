import Foundation
import IOKit

// Учёт энергопотребления всего Mac.
//
// Пока Mac работает, датчик SMC показывает общую мощность системы в ваттах, и от сети, и от батареи.
// Значение читается раз в несколько секунд и складывается в ватт-часы. Во сне программа не работает:
// от батареи расход оценивается по тому, сколько заряда ушло, от сети он неизвестен и не учитывается.

/// Текущие показания датчиков.
struct PowerReading {
    var watts: Double?          // общая мощность Mac
    var batteryWh: Double?      // энергия в батарее, если Mac работает от неё
}

final class PowerSensor {
    private let smc = SMC()

    func read() -> PowerReading {
        let battery = Self.batteryProperties()
        let volts = (battery["Voltage"] as? NSNumber).map { $0.doubleValue / 1000 }
        let external = battery["ExternalConnected"] as? Bool ?? true
        var reading = PowerReading()
        if !external, let volts, let charge = battery["AppleRawCurrentCapacity"] as? NSNumber {
            reading.batteryWh = charge.doubleValue / 1000 * volts
        }

        let telemetry = battery["PowerTelemetryData"] as? [String: Any]
        let load = (telemetry?["SystemLoad"] as? NSNumber).map { $0.doubleValue / 1000 }
        var candidates = [systemPower(), load]
        if !external, let volts, let amperage = battery["Amperage"] as? NSNumber {
            // Ток разряда отрицательный, иногда записан как беззнаковое число.
            candidates.append(volts * abs(Double(Int64(truncatingIfNeeded: amperage.uint64Value))) / 1000)
        }
        reading.watts = candidates.compactMap { $0 }.first { $0.isFinite && $0 > 0.05 && $0 < 500 }
        return reading
    }

    /// Ключ PSTR: общая мощность системы, число float.
    private func systemPower() -> Double? {
        guard let bytes = smc?.read("PSTR"), bytes.count == 4 else { return nil }
        var bits: UInt32 = 0
        for byte in bytes.reversed() { bits = bits << 8 | UInt32(byte) }    // младший байт первый
        return Double(Float(bitPattern: bits))
    }

    static func batteryProperties() -> [String: Any] {
        let service = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("AppleSmartBattery"))
        guard service != 0 else { return [:] }
        defer { IOObjectRelease(service) }
        var properties: Unmanaged<CFMutableDictionary>?
        guard IORegistryEntryCreateCFProperties(service, &properties, kCFAllocatorDefault, 0) == kIOReturnSuccess else { return [:] }
        return properties?.takeRetainedValue() as? [String: Any] ?? [:]
    }
}

/// Энергия за один день, Вт·ч.
struct DayEnergy: Codable, Equatable {
    var awake = 0.0
    var asleep = 0.0    // оценка по расходу батареи во сне
    var total: Double { awake + asleep }
}

/// Складывает показания по дням. Датчики и часы передаются снаружи, чтобы расчёт можно было проверить.
struct EnergyLog {
    struct Moment {
        var date: Date
        var uptime: Double      // идёт, только пока Mac не спит
        var elapsed: Double     // идёт и во сне
        var reading: PowerReading
    }

    private(set) var days: [String: DayEnergy]
    private var last: Moment?
    var calendar = Calendar(identifier: .gregorian)

    init(days: [String: DayEnergy] = [:]) { self.days = days }

    mutating func add(_ now: Moment) {
        defer { last = now }
        guard let last else { return }
        let awake = now.uptime - last.uptime
        let asleep = max(0, now.elapsed - last.elapsed - awake)
        guard awake >= 0 else { return }

        var used = 0.0
        // Если показаний долго не было, расход неизвестен.
        if awake <= 120, let a = last.reading.watts, let b = now.reading.watts {
            used = (a + b) / 2 * awake / 3600
            record(used, asleep: false, from: now.date.addingTimeInterval(-awake), to: now.date)
        }
        if asleep > 30, let before = last.reading.batteryWh, let after = now.reading.batteryWh {
            record(max(0, before - after - used), asleep: true,
                   from: now.date.addingTimeInterval(-awake - asleep), to: now.date.addingTimeInterval(-awake))
        }
    }

    /// Делит энергию между днями, если промежуток захватил полночь.
    private mutating func record(_ energy: Double, asleep: Bool, from start: Date, to end: Date) {
        let length = end.timeIntervalSince(start)
        guard energy > 0, length > 0 else { return }
        var cursor = start
        while cursor < end {
            guard let midnight = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: cursor)) else { return }
            let next = min(midnight, end)
            let part = energy * next.timeIntervalSince(cursor) / length
            let day = key(cursor)
            if asleep { days[day, default: DayEnergy()].asleep += part }
            else { days[day, default: DayEnergy()].awake += part }
            cursor = next
        }
    }

    func key(_ date: Date) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }

    /// Сумма за дни от первого до последнего включительно; nil, если записей нет.
    func total(from first: Date, to last: Date) -> DayEnergy? {
        let range = key(first)...max(key(first), key(last))
        let found = days.filter { range.contains($0.key) }.values
        guard !found.isEmpty else { return nil }
        return found.reduce(into: DayEnergy()) { $0.awake += $1.awake; $0.asleep += $1.asleep }
    }
}

/// Выбранный в календаре период. Если его нет, показывается сегодняшний день.
struct EnergyPeriod: Codable, Equatable {
    var first: Date
    var last: Date
}

final class EnergyMeter: ObservableObject {
    @Published private(set) var log: EnergyLog
    @Published private(set) var available = true    // датчик мощности найден
    private(set) var watts: Double?                 // последнее показание
    @Published var showInMenu = UserDefaults.standard.object(forKey: "energyInMenu") as? Bool ?? true {
        didSet { UserDefaults.standard.set(showInMenu, forKey: "energyInMenu"); onChange?() }
    }
    @Published var period: EnergyPeriod? {
        didSet {
            UserDefaults.standard.set(period.flatMap { try? JSONEncoder().encode($0) }, forKey: "energyPeriod")
            onChange?()
        }
    }
    var onChange: (() -> Void)?

    private let sensor = Demo.current == nil ? PowerSensor() : nil
    private var saved = Date()
    private var removed = false

    private static let folder = FileManager.default.homeDirectoryForCurrentUser
        .appendingPathComponent("Library/Application Support/FishCharge")
    private static let file = folder.appendingPathComponent("energy.json")

    init() {
        if Demo.current != nil {
            log = EnergyLog(days: Self.sample())
            return
        }
        if let data = try? Data(contentsOf: Self.file) {
            if let days = try? JSONDecoder().decode([String: DayEnergy].self, from: data) {
                log = EnergyLog(days: days)
            } else {
                // Файл повреждён: откладываем его в сторону, а не затираем.
                let copy = Self.folder.appendingPathComponent("energy-damaged-\(Int(Date().timeIntervalSince1970)).json")
                try? FileManager.default.moveItem(at: Self.file, to: copy)
                log = EnergyLog()
            }
        } else {
            log = EnergyLog()
        }
        period = UserDefaults.standard.data(forKey: "energyPeriod").flatMap { try? JSONDecoder().decode(EnergyPeriod.self, from: $0) }
    }

    func tick() {
        guard let sensor, !removed else { return }
        let reading = sensor.read()
        watts = reading.watts
        if available != (reading.watts != nil) { available = reading.watts != nil }
        log.add(EnergyLog.Moment(date: Date(),
                                 uptime: Self.seconds(CLOCK_UPTIME_RAW),
                                 elapsed: Self.seconds(CLOCK_MONOTONIC_RAW), reading: reading))
        if Date().timeIntervalSince(saved) >= 60 { save() }
    }

    private static func seconds(_ clock: clockid_t) -> Double {
        Double(clock_gettime_nsec_np(clock)) / 1e9
    }

    func save() {
        guard sensor != nil, !removed, !log.days.isEmpty else { return }
        saved = Date()
        try? FileManager.default.createDirectory(at: Self.folder, withIntermediateDirectories: true)
        try? JSONEncoder().encode(log.days).write(to: Self.file, options: .atomic)
    }

    /// Удаляет накопленные данные вместе с программой.
    func remove() {
        removed = true
        try? FileManager.default.removeItem(at: Self.folder)
    }

    var selected: EnergyPeriod { period ?? EnergyPeriod(first: Date(), last: Date()) }

    // MARK: тексты

    func periodText(_ language: Language) -> String {
        guard let period else { return language.strings.energyToday }
        let formatter = DateIntervalFormatter()
        formatter.locale = Locale(identifier: language.rawValue)
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: period.first, to: period.last)
    }

    func amountText(_ language: Language) -> String {
        guard let energy = log.total(from: selected.first, to: selected.last) else { return language.strings.energyNoData }
        return Self.text(energy.total, language)
    }

    /// Доля сна, если она заметна.
    func sleepText(_ language: Language) -> String? {
        guard let energy = log.total(from: selected.first, to: selected.last), energy.asleep >= 0.1 else { return nil }
        return language.strings.energyAsleep(Self.text(energy.asleep, language))
    }

    func sinceText(_ language: Language) -> String? {
        guard let first = log.days.keys.min() else { return nil }
        let parts = first.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3,
              let date = log.calendar.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2])) else { return nil }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: language.rawValue)
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return language.strings.energySince(formatter.string(from: date))
    }

    static func text(_ wattHours: Double, _ language: Language) -> String {
        let kilo = wattHours >= 1000
        let value = kilo ? wattHours / 1000 : wattHours
        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: language.rawValue)
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = kilo ? 2 : value < 100 ? 1 : 0
        let number = formatter.string(from: NSNumber(value: value)) ?? String(value)
        return number + " " + (kilo ? language.strings.unitKWh : language.strings.unitWh)
    }

    /// Условные данные для скриншотов.
    private static func sample() -> [String: DayEnergy] {
        let log = EnergyLog()
        var days: [String: DayEnergy] = [:]
        for (ago, value) in [68.0, 142, 96, 173, 121, 54, 88].enumerated() {
            guard let date = log.calendar.date(byAdding: .day, value: -ago, to: Date()) else { continue }
            days[log.key(date)] = DayEnergy(awake: value, asleep: 2.4)
        }
        return days
    }
}

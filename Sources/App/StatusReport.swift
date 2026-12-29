import Foundation

/// Ответ бота на команду «Состояние».
struct StatusReport {
    let model: Model
    let history: MacHistory
    let load: MacInfo.Load

    private var language: Language { model.language }
    private var r: RemoteStrings { language.remote }
    private var s: Strings { language.strings }

    var text: String {
        [
            ["💻 " + MacInfo.name] + power,
            energy,
            system,
            programs
        ].filter { !$0.isEmpty }.map { $0.joined(separator: "\n") }.joined(separator: "\n\n")
    }

    // MARK: части

    private var power: [String] {
        var lines: [String] = []
        if let battery = model.battery {
            var charge = s.charge(battery.percent)
            if !battery.onAC { charge += ", " + (MacInfo.timeLeft.map { r.timeLeft(duration($0)) } ?? r.timeLeftUnknown) }
            lines.append("🔋 " + charge)
            lines.append("⚙️ " + model.helperText)
            var source = battery.pluggedIn ? r.chargerOn : r.chargerOff
            if let span = history.mains { source += ", " + (span.on ? r.onMains : r.onBattery)(ago(span)) }
            lines.append("🔌 " + source)
        } else {
            lines.append("🔋 " + s.noBattery)
        }
        lines.append("🍃 " + (model.lowPower ? r.lowPowerIsOn : r.lowPowerIsOff))

        let screen = history.display
        lines.append("🖥 " + (screen.on ? r.screenLit : r.screenDark)(ago(screen)))
        lines.append((MacInfo.locked ? "🔒 " + r.isLocked : "🔓 " + r.isUnlocked) + ", " + r.untouched(duration(MacInfo.idle)))
        return lines
    }

    private var energy: [String] {
        var lines: [String] = []
        let today = model.energy.log.total(from: Date(), to: Date()).map { r.energyToday(EnergyMeter.text($0.total, language)) }
        let now = model.energy.watts.map { r.usesNow(number($0, digits: 1)) }
        if now != nil || today != nil { lines.append("⚡️ " + join([now, today])) }

        let battery = MacInfo.batteryDetails()
        if model.battery?.pluggedIn == true, battery.adapterWatts != nil || battery.chargingWatts != nil {
            lines.append("🔌 " + join([battery.adapterWatts.map { r.adapter(String($0)) },
                                       battery.chargingWatts.map { r.intoBattery(number($0, digits: 0)) }]))
        }
        let details = [battery.celsius.map { number($0, digits: 0) + " °C" }, battery.capacity.map(r.capacity), battery.cycles.map(r.cycles)]
        if model.battery != nil, details.contains(where: { $0 != nil }) { lines.append("🩺 " + r.battery + ": " + join(details)) }
        return lines
    }

    private var system: [String] {
        var lines: [String] = []
        if let cpu = load.cpu { lines.append("🧠 " + r.cpu(number(cpu, digits: 0))) }
        if let used = MacInfo.usedMemory() {
            let total = Double(ProcessInfo.processInfo.physicalMemory) / 1_073_741_824
            lines.append("🗂 " + r.memory(number(Double(used) / 1_073_741_824, digits: 1), number(total, digits: 0))
                         + (MacInfo.memoryIsTight ? ", " + r.memoryIsTight : ""))
        }
        if let disk = MacInfo.disk() {
            lines.append("💾 " + r.disk(number(Double(disk.free) / 1e9, digits: 0), number(Double(disk.total) / 1e9, digits: 0)))
        }
        lines.append("🌡 " + heat)
        let awake = MacInfo.keepingAwake()
        lines.append("☕️ " + (awake.isEmpty ? r.nothingKeepsAwake : r.keepsAwake(awake.joined(separator: ", "))))
        return lines
    }

    private var programs: [String] {
        var lines: [String] = []
        let open = MacInfo.openPrograms()
        if !open.isEmpty { lines.append("🪟 " + r.openPrograms(open.joined(separator: ", "))) }
        let heaviest = MacInfo.heaviest(load.programs)
        guard !heaviest.isEmpty else { return lines }
        lines.append("")
        lines.append("📊 " + r.heaviest)
        for (index, program) in heaviest.enumerated() {
            lines.append("\(index + 1). \(program.name): " + r.usage(number(program.cpu, digits: 0), number(program.energy, digits: 0)))
        }
        lines.append(r.usageNote)
        return lines
    }

    private var heat: String {
        switch ProcessInfo.processInfo.thermalState {
        case .fair: return r.heatFair
        case .serious: return r.heatSerious
        case .critical: return r.heatCritical
        default: return r.heatNormal
        }
    }

    // MARK: числа и время

    private func join(_ parts: [String?]) -> String {
        let text = parts.compactMap { $0 }.joined(separator: ", ")
        return text.prefix(1).uppercased() + text.dropFirst()
    }

    private func ago(_ span: MacHistory.Span) -> String {
        let length = Date().timeIntervalSince(span.since)
        return span.exact ? duration(length) : r.atLeast(duration(max(60, length)))
    }

    private func duration(_ seconds: TimeInterval) -> String {
        guard seconds >= 60 else { return r.underMinute }
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: language.rawValue)
        let formatter = DateComponentsFormatter()
        formatter.calendar = calendar
        formatter.allowedUnits = [.day, .hour, .minute]
        formatter.unitsStyle = .short
        formatter.maximumUnitCount = 2
        return formatter.string(from: seconds) ?? "\(Int(seconds / 60))"
    }

    private func number(_ value: Double, digits: Int) -> String {
        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: language.rawValue)
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = digits
        return formatter.string(from: NSNumber(value: value)) ?? String(value)
    }
}

import AppKit
import SwiftUI

struct EnergySection: View {
    @ObservedObject var meter: EnergyMeter
    let language: Language
    @State private var showCalendar = false

    private var s: Strings { language.strings }

    var body: some View {
        Section(s.sectionEnergy) {
            Toggle(s.energyInMenu, isOn: $meter.showInMenu)
            LabeledContent(s.energyPeriod) {
                Button { showCalendar.toggle() } label: {
                    Label(meter.periodText(language), systemImage: "calendar")
                }
                .popover(isPresented: $showCalendar, arrowEdge: .bottom) {
                    EnergyCalendar(meter: meter, language: language, isPresented: $showCalendar)
                }
            }
            LabeledContent(s.energyUsed) { Text(meter.amountText(language)).bold() }
            if let sleep = meter.sleepText(language) {
                Text(sleep).font(.callout).foregroundStyle(.secondary)
            }
            if !meter.available {
                Text(s.energyUnavailable).font(.callout).foregroundStyle(.red)
            }
            Text([s.energyHint, meter.sinceText(language)].compactMap { $0 }.joined(separator: "\n"))
                .font(.callout).foregroundStyle(.secondary)
        }
    }
}

struct EnergyCalendar: View {
    @ObservedObject var meter: EnergyMeter
    let language: Language
    @Binding var isPresented: Bool

    var body: some View {
        VStack(spacing: 12) {
            RangeCalendar(period: $meter.period, language: language).fixedSize()
            Text(language.strings.energyCalendarHint)
                .font(.callout).foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            HStack {
                Button(language.strings.energyToday) { meter.period = nil }
                Spacer()
                Text(meter.amountText(language)).bold()
                Spacer()
                Button(language.strings.energyDone) { isPresented = false }.keyboardShortcut(.defaultAction)
            }
        }
        .padding()
        .frame(width: 260)
    }
}

/// Календарь macOS, в котором можно выбрать день или несколько дней подряд. В SwiftUI такого режима нет.
struct RangeCalendar: NSViewRepresentable {
    @Binding var period: EnergyPeriod?
    let language: Language

    func makeNSView(context: Context) -> NSDatePicker {
        let picker = NSDatePicker()
        picker.datePickerStyle = .clockAndCalendar
        picker.datePickerElements = .yearMonthDay
        picker.datePickerMode = .range
        picker.isBezeled = false
        picker.drawsBackground = false
        picker.calendar = Calendar(identifier: .gregorian)
        picker.target = context.coordinator
        picker.action = #selector(Coordinator.changed(_:))
        return picker
    }

    func updateNSView(_ picker: NSDatePicker, context: Context) {
        context.coordinator.parent = self
        picker.locale = Locale(identifier: language.rawValue)
        picker.maxDate = Date()
        let calendar = Calendar(identifier: .gregorian)
        let first = calendar.startOfDay(for: period?.first ?? Date())
        let last = calendar.startOfDay(for: period?.last ?? Date())
        if picker.dateValue != first { picker.dateValue = first }
        let length = last.timeIntervalSince(first)
        if picker.timeInterval != length { picker.timeInterval = length }
    }

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    final class Coordinator: NSObject {
        var parent: RangeCalendar
        init(_ parent: RangeCalendar) { self.parent = parent }

        @objc func changed(_ picker: NSDatePicker) {
            let calendar = Calendar(identifier: .gregorian)
            let first = calendar.startOfDay(for: picker.dateValue)
            let last = min(Date(), picker.dateValue.addingTimeInterval(max(0, picker.timeInterval)))
            // Сегодняшний день хранится как «сегодня», чтобы завтра показывать уже новый день.
            let today = calendar.isDateInToday(first)
            parent.period = today ? nil : EnergyPeriod(first: first, last: calendar.startOfDay(for: last))
        }
    }
}

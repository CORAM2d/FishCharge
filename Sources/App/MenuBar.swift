import AppKit

// Замена стандартного значка батареи: macOS прячет свой, а FishCharge встаёт у Пункта управления.
// Проверено на macOS 15, 26 и 27: стандартный значок исчезает и возвращается сразу, права администратора не нужны.

/// Стандартный значок батареи. Это тот же выключатель, что «Системные настройки» → «Строка меню» → «Батарея».
enum SystemBatteryIcon {
    private static let app = "com.apple.controlcenter" as CFString
    private static let key = "Battery" as CFString
    private static let saved = "systemBatteryIcon"      // значение до замены, -1, если его не было
    private static let shownBit = 2, hiddenBit = 8      // остальные биты относятся к Пункту управления

    private static var value: Int? {
        get { CFPreferencesCopyValue(key, app, kCFPreferencesCurrentUser, kCFPreferencesCurrentHost) as? Int }
        set {
            CFPreferencesSetValue(key, newValue as CFNumber?, app, kCFPreferencesCurrentUser, kCFPreferencesCurrentHost)
            CFPreferencesSynchronize(app, kCFPreferencesCurrentUser, kCFPreferencesCurrentHost)
        }
    }

    private static var isHidden: Bool { (value ?? 0) & hiddenBit != 0 }

    /// Если значок и так скрыт, его выключил сам пользователь или прежний запуск FishCharge. Тогда менять нечего.
    static func hide() {
        guard !isHidden else { return }
        UserDefaults.standard.set(value ?? -1, forKey: saved)
        value = (value ?? 0) & ~shownBit | hiddenBit
    }

    /// Возвращает только то, что скрыла программа.
    static func restore() {
        guard let old = UserDefaults.standard.object(forKey: saved) as? Int else { return }
        UserDefaults.standard.removeObject(forKey: saved)
        if isHidden { value = old < 0 ? nil : old }
    }
}

extension NSStatusItem {
    private static let pinnedName = "FishChargeBattery"

    /// Ставит значок вплотную к Пункту управления или возвращает туда, где он стоял раньше.
    /// Место macOS берёт из настроек программы по имени значка и считает от правого края экрана, 0 означает правее всех.
    /// Правее Пункта управления и часов macOS никого не пускает.
    func pin(_ on: Bool) {
        if on { UserDefaults.standard.set(0, forKey: "NSStatusItem Preferred Position \(Self.pinnedName)") }
        autosaveName = on ? Self.pinnedName : nil
    }
}

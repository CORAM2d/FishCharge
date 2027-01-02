import Foundation

// Тексты замены стандартного значка батареи на всех языках программы. Остальные тексты в Strings.swift.
struct MenuBarStrings {
    let replace: String
    let replaceHint: String
}

extension Language {
    var menuBar: MenuBarStrings {
        switch self {
        case .en: return MenuBarStrings(
            replace: "Replace the macOS battery icon",
            replaceHint: "Hides the macOS battery icon and keeps the FishCharge icon right next to Control Center. When FishCharge is closed, the macOS icon comes back.")
        case .pl: return MenuBarStrings(
            replace: "Zastąp ikonę baterii macOS",
            replaceHint: "Ukrywa ikonę baterii macOS i umieszcza ikonę FishCharge tuż obok Centrum sterowania. Po zamknięciu FishCharge ikona macOS wraca.")
        case .es: return MenuBarStrings(
            replace: "Sustituir el icono de batería de macOS",
            replaceHint: "Oculta el icono de batería de macOS y coloca el de FishCharge justo al lado del centro de control. Al cerrar FishCharge, el icono de macOS vuelve.")
        case .ja: return MenuBarStrings(
            replace: "macOSのバッテリーアイコンと置き換える",
            replaceHint: "macOSのバッテリーアイコンを隠し、FishChargeのアイコンをコントロールセンターのすぐ左に表示します。FishChargeを終了すると、macOSのアイコンが戻ります。")
        case .ru: return MenuBarStrings(
            replace: "Заменить стандартный значок батареи",
            replaceHint: "Скрывает значок батареи macOS и ставит значок FishCharge слева от Пункта управления. Если закрыть FishCharge, значок macOS вернётся.")
        }
    }
}

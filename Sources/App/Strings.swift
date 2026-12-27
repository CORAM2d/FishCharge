import Foundation

// Языки программы и все её тексты. Новый язык: добавьте его в Language и заполните Strings,
// пропущенную строку найдёт компилятор.
enum Language: String, CaseIterable, Identifiable {
    case en, pl, es, ja, ru

    var id: String { rawValue }

    var name: String {
        switch self {
        case .en: return "English"
        case .pl: return "Polski"
        case .es: return "Español"
        case .ja: return "日本語"
        case .ru: return "Русский"
        }
    }

    var strings: Strings {
        switch self {
        case .en: return .en
        case .pl: return .pl
        case .es: return .es
        case .ja: return .ja
        case .ru: return .ru
        }
    }

    /// Выбранный язык, а до первого выбора язык системы. Если его нет в списке, английский.
    static var saved: Language {
        if let code = UserDefaults.standard.string(forKey: "language"), let language = Language(rawValue: code) {
            return language
        }
        return Locale.preferredLanguages.lazy.compactMap { Language(rawValue: String($0.prefix(2))) }.first ?? .en
    }

    func save() { UserDefaults.standard.set(rawValue, forKey: "language") }
}

struct Strings {
    let charge: (Int) -> String
    let cableConnected: String
    let onBattery: String
    let noBattery: String
    let chargeLimit: String
    let lowPowerMode: String
    let settings: String
    let systemBattery: String
    let quit: String
    let helperSilent: String
    let error: (String) -> String
    let errorDenied: String
    let errorUnsupported: String
    let limitOff: String
    let holdingOnBattery: String
    let holding: String
    let chargingTo: (Int) -> String
    let chargingToAdapter: (Int) -> String
    let saveFailed: String
    let autostartFailed: (String) -> String
    let lowPowerFailed: String
    let allowNotifications: String
    let halfYes: String
    let no: String
    let halfBody: String
    let limitReached: String
    let limitReachedBody: (Int, Int) -> String
    let lowTitle: (Int) -> String
    let lowBody: String
    let askTitle: String
    let askBody: String
    let askYes: String
    let sectionCharging: String
    let limitCharging: String
    let maxCharge: (Int) -> String
    let resumeGap: (Int) -> String
    let sectionPower: String
    let askAtHalf: String
    let sectionNotifications: String
    let notifyLimit: String
    let notifyLow: (Int) -> String
    let sectionGeneral: String
    let language: String
    let openAtLogin: String
    let showCharge: String
    let version: String
    let setupTitle: (String) -> String
    let setupBody: String
    let setupInstall: String
    let later: String
    let setupPrompt: String
    let setupFailed: String
    let sectionService: String
    let setupItem: String
    let removeItem: String
    let removeTitle: String
    let removeBody: String
    let removeConfirm: String
    let removePrompt: String
    let removeFailed: String
    let cancel: String
}

extension Strings {
    static let en = Strings(
        charge: { "Charge: \($0)%" },
        cableConnected: "charger connected",
        onBattery: "on battery",
        noBattery: "Battery not found",
        chargeLimit: "Charge Limit",
        lowPowerMode: "Low Power Mode",
        settings: "Settings…",
        systemBattery: "macOS Battery Settings…",
        quit: "Quit",
        helperSilent: "Charging service is not responding, the limit is off",
        error: { "Error: \($0)" },
        errorDenied: "macOS does not allow power control",
        errorUnsupported: "this firmware is not supported",
        limitOff: "Limit is off",
        holdingOnBattery: "Holding the limit: Mac is running on battery",
        holding: "Charging stopped at the limit",
        chargingTo: { "Charging to \($0)%" },
        chargingToAdapter: { "Charging to \($0)% (adapter mode)" },
        saveFailed: "Could not save the settings. Choose Install or Repair below.",
        autostartFailed: { "Open at login: \($0)" },
        lowPowerFailed: "Could not switch Low Power Mode.",
        allowNotifications: "Allow notifications: System Settings → Notifications → FishCharge.",
        halfYes: "Yes, turn on Low Power Mode",
        no: "No",
        halfBody: "Planning to use the battery for a while? I can turn on Low Power Mode.",
        limitReached: "Charge limit reached",
        limitReachedBody: { "Charge: \($0)%. Limit: \($1)%." },
        lowTitle: { "Battery is down to \($0)%" },
        lowBody: "Connect the charger.",
        askTitle: "Planning to use the battery for a while?",
        askBody: "Low Power Mode makes the battery last longer.",
        askYes: "Yes, Turn On",
        sectionCharging: "Charging",
        limitCharging: "Limit charging",
        maxCharge: { "Maximum charge: \($0)%" },
        resumeGap: { "Resume charging \($0)% below the limit" },
        sectionPower: "Power Saving",
        askAtHalf: "Ask about it at 50% charge",
        sectionNotifications: "Notifications",
        notifyLimit: "Charge limit reached",
        notifyLow: { "Charge dropped to \($0)%" },
        sectionGeneral: "General",
        language: "Language",
        openAtLogin: "Open at login",
        showCharge: "Show charge level on the icon",
        version: "Version",
        setupTitle: { "Install FishCharge \($0)?" },
        setupBody: "FishCharge will be copied to Applications, and the service that controls charging will be installed or updated. macOS will ask for an administrator password.",
        setupInstall: "Install",
        later: "Later",
        setupPrompt: "FishCharge wants to install the charging service.",
        setupFailed: "Installation failed",
        sectionService: "Charging Service",
        setupItem: "Install or Repair…",
        removeItem: "Uninstall FishCharge…",
        removeTitle: "Uninstall FishCharge?",
        removeBody: "The app, the charging service and the charge limit will be removed. Your Mac will charge as usual.",
        removeConfirm: "Uninstall",
        removePrompt: "FishCharge wants to remove the charging service.",
        removeFailed: "Could not uninstall",
        cancel: "Cancel"
    )

    static let pl = Strings(
        charge: { "Naładowanie: \($0)%" },
        cableConnected: "ładowarka podłączona",
        onBattery: "zasilanie z baterii",
        noBattery: "Nie znaleziono baterii",
        chargeLimit: "Limit ładowania",
        lowPowerMode: "Tryb niskiego zużycia energii",
        settings: "Ustawienia…",
        systemBattery: "Ustawienia baterii macOS…",
        quit: "Zakończ",
        helperSilent: "Usługa ładowania nie odpowiada, limit nie działa",
        error: { "Błąd: \($0)" },
        errorDenied: "macOS nie pozwala sterować zasilaniem",
        errorUnsupported: "to oprogramowanie układowe nie jest obsługiwane",
        limitOff: "Limit wyłączony",
        holdingOnBattery: "Utrzymuję limit: Mac korzysta z baterii",
        holding: "Ładowanie zatrzymane na limicie",
        chargingTo: { "Ładowanie do \($0)%" },
        chargingToAdapter: { "Ładowanie do \($0)% (tryb zasilacza)" },
        saveFailed: "Nie udało się zapisać ustawień. Wybierz poniżej „Zainstaluj lub napraw”.",
        autostartFailed: { "Otwieranie podczas logowania: \($0)" },
        lowPowerFailed: "Nie udało się przełączyć trybu niskiego zużycia energii.",
        allowNotifications: "Zezwól na powiadomienia: Ustawienia systemowe → Powiadomienia → FishCharge.",
        halfYes: "Tak, włącz tryb niskiego zużycia energii",
        no: "Nie",
        halfBody: "Planujesz długo pracować na baterii? Mogę włączyć tryb niskiego zużycia energii.",
        limitReached: "Osiągnięto limit ładowania",
        limitReachedBody: { "Naładowanie: \($0)%. Limit: \($1)%." },
        lowTitle: { "Poziom baterii spadł do \($0)%" },
        lowBody: "Podłącz ładowarkę.",
        askTitle: "Planujesz długo pracować na baterii?",
        askBody: "Tryb niskiego zużycia energii wydłuży czas pracy.",
        askYes: "Tak, włącz",
        sectionCharging: "Ładowanie",
        limitCharging: "Ograniczaj ładowanie",
        maxCharge: { "Maksymalne naładowanie: \($0)%" },
        resumeGap: { "Wznawiaj ładowanie \($0)% poniżej limitu" },
        sectionPower: "Oszczędzanie energii",
        askAtHalf: "Pytaj o to przy 50% naładowania",
        sectionNotifications: "Powiadomienia",
        notifyLimit: "Osiągnięto limit ładowania",
        notifyLow: { "Naładowanie spadło do \($0)%" },
        sectionGeneral: "Ogólne",
        language: "Język",
        openAtLogin: "Otwieraj podczas logowania",
        showCharge: "Pokazuj poziom naładowania na ikonie",
        version: "Wersja",
        setupTitle: { "Zainstalować FishCharge \($0)?" },
        setupBody: "FishCharge zostanie skopiowany do folderu Aplikacje, a usługa sterująca ładowaniem zostanie zainstalowana lub zaktualizowana. macOS poprosi o hasło administratora.",
        setupInstall: "Zainstaluj",
        later: "Później",
        setupPrompt: "FishCharge chce zainstalować usługę ładowania.",
        setupFailed: "Instalacja nie powiodła się",
        sectionService: "Usługa ładowania",
        setupItem: "Zainstaluj lub napraw…",
        removeItem: "Odinstaluj FishCharge…",
        removeTitle: "Odinstalować FishCharge?",
        removeBody: "Aplikacja, usługa ładowania i limit zostaną usunięte. Mac będzie ładować się jak zwykle.",
        removeConfirm: "Odinstaluj",
        removePrompt: "FishCharge chce usunąć usługę ładowania.",
        removeFailed: "Nie udało się odinstalować",
        cancel: "Anuluj"
    )

    static let es = Strings(
        charge: { "Carga: \($0) %" },
        cableConnected: "cargador conectado",
        onBattery: "con batería",
        noBattery: "No se encontró la batería",
        chargeLimit: "Límite de carga",
        lowPowerMode: "Modo de bajo consumo",
        settings: "Ajustes…",
        systemBattery: "Ajustes de batería de macOS…",
        quit: "Salir",
        helperSilent: "El servicio de carga no responde; el límite no funciona",
        error: { "Error: \($0)" },
        errorDenied: "macOS no permite controlar la alimentación",
        errorUnsupported: "este firmware no es compatible",
        limitOff: "Límite desactivado",
        holdingOnBattery: "Manteniendo el límite: el Mac usa la batería",
        holding: "Carga detenida en el límite",
        chargingTo: { "Cargando hasta el \($0) %" },
        chargingToAdapter: { "Cargando hasta el \($0) % (modo adaptador)" },
        saveFailed: "No se pudieron guardar los ajustes. Elige «Instalar o reparar» más abajo.",
        autostartFailed: { "Abrir al iniciar sesión: \($0)" },
        lowPowerFailed: "No se pudo cambiar el modo de bajo consumo.",
        allowNotifications: "Permite las notificaciones: Ajustes del Sistema → Notificaciones → FishCharge.",
        halfYes: "Sí, activar el modo de bajo consumo",
        no: "No",
        halfBody: "¿Vas a usar la batería durante mucho tiempo? Puedo activar el modo de bajo consumo.",
        limitReached: "Límite de carga alcanzado",
        limitReachedBody: { "Carga: \($0) %. Límite: \($1) %." },
        lowTitle: { "La batería ha bajado al \($0) %" },
        lowBody: "Conecta el cargador.",
        askTitle: "¿Vas a usar la batería durante mucho tiempo?",
        askBody: "El modo de bajo consumo alarga la duración de la batería.",
        askYes: "Sí, activar",
        sectionCharging: "Carga",
        limitCharging: "Limitar la carga",
        maxCharge: { "Carga máxima: \($0) %" },
        resumeGap: { "Reanudar la carga un \($0) % por debajo del límite" },
        sectionPower: "Ahorro de energía",
        askAtHalf: "Preguntar al llegar al 50 % de carga",
        sectionNotifications: "Notificaciones",
        notifyLimit: "Límite de carga alcanzado",
        notifyLow: { "La carga ha bajado al \($0) %" },
        sectionGeneral: "General",
        language: "Idioma",
        openAtLogin: "Abrir al iniciar sesión",
        showCharge: "Mostrar el nivel de carga en el icono",
        version: "Versión",
        setupTitle: { "¿Instalar FishCharge \($0)?" },
        setupBody: "FishCharge se copiará en Aplicaciones y se instalará o actualizará el servicio que controla la carga. macOS pedirá una contraseña de administrador.",
        setupInstall: "Instalar",
        later: "Más tarde",
        setupPrompt: "FishCharge quiere instalar el servicio de carga.",
        setupFailed: "No se pudo instalar",
        sectionService: "Servicio de carga",
        setupItem: "Instalar o reparar…",
        removeItem: "Desinstalar FishCharge…",
        removeTitle: "¿Desinstalar FishCharge?",
        removeBody: "Se eliminarán la app, el servicio de carga y el límite. El Mac se cargará como siempre.",
        removeConfirm: "Desinstalar",
        removePrompt: "FishCharge quiere eliminar el servicio de carga.",
        removeFailed: "No se pudo desinstalar",
        cancel: "Cancelar"
    )

    static let ja = Strings(
        charge: { "充電残量：\($0)%" },
        cableConnected: "充電器を接続中",
        onBattery: "バッテリーで動作中",
        noBattery: "バッテリーが見つかりません",
        chargeLimit: "充電の上限",
        lowPowerMode: "低電力モード",
        settings: "設定…",
        systemBattery: "macOSのバッテリー設定…",
        quit: "終了",
        helperSilent: "充電サービスが応答しないため、上限は機能していません",
        error: { "エラー：\($0)" },
        errorDenied: "macOSが電源の制御を許可していません",
        errorUnsupported: "このファームウェアには対応していません",
        limitOff: "上限はオフです",
        holdingOnBattery: "上限を維持中：Macはバッテリーで動作しています",
        holding: "上限で充電を停止しました",
        chargingTo: { "\($0)%まで充電します" },
        chargingToAdapter: { "\($0)%まで充電します（アダプタモード）" },
        saveFailed: "設定を保存できませんでした。下の「インストールまたは修復」を選んでください。",
        autostartFailed: { "ログイン時に開く：\($0)" },
        lowPowerFailed: "低電力モードを切り替えられませんでした。",
        allowNotifications: "通知を許可してください：システム設定 → 通知 → FishCharge",
        halfYes: "低電力モードをオンにする",
        no: "いいえ",
        halfBody: "しばらくバッテリーで使用しますか？低電力モードをオンにできます。",
        limitReached: "充電の上限に達しました",
        limitReachedBody: { "充電残量：\($0)%、上限：\($1)%" },
        lowTitle: { "バッテリー残量が\($0)%になりました" },
        lowBody: "充電器を接続してください。",
        askTitle: "しばらくバッテリーで使用しますか？",
        askBody: "低電力モードにすると、バッテリーが長持ちします。",
        askYes: "オンにする",
        sectionCharging: "充電",
        limitCharging: "充電を制限する",
        maxCharge: { "最大充電量：\($0)%" },
        resumeGap: { "上限より\($0)%下がったら充電を再開" },
        sectionPower: "省電力",
        askAtHalf: "残量50%で確認する",
        sectionNotifications: "通知",
        notifyLimit: "充電の上限に達したとき",
        notifyLow: { "残量が\($0)%まで下がったとき" },
        sectionGeneral: "一般",
        language: "言語",
        openAtLogin: "ログイン時に開く",
        showCharge: "アイコンに充電残量を表示",
        version: "バージョン",
        setupTitle: { "FishCharge \($0)をインストールしますか？" },
        setupBody: "FishChargeを「アプリケーション」にコピーし、充電を制御するサービスをインストールまたは更新します。macOSが管理者のパスワードを求めます。",
        setupInstall: "インストール",
        later: "あとで",
        setupPrompt: "FishChargeが充電サービスをインストールしようとしています。",
        setupFailed: "インストールできませんでした",
        sectionService: "充電サービス",
        setupItem: "インストールまたは修復…",
        removeItem: "FishChargeをアンインストール…",
        removeTitle: "FishChargeをアンインストールしますか？",
        removeBody: "アプリ、充電サービス、上限の設定が削除されます。Macは通常どおり充電されます。",
        removeConfirm: "アンインストール",
        removePrompt: "FishChargeが充電サービスを削除しようとしています。",
        removeFailed: "アンインストールできませんでした",
        cancel: "キャンセル"
    )

    static let ru = Strings(
        charge: { "Заряд \($0)%" },
        cableConnected: "кабель подключён",
        onBattery: "от батареи",
        noBattery: "Батарея не найдена",
        chargeLimit: "Лимит зарядки",
        lowPowerMode: "Режим энергосбережения",
        settings: "Настройки…",
        systemBattery: "Настройки батареи macOS…",
        quit: "Выйти",
        helperSilent: "Служба зарядки не отвечает — лимит не действует",
        error: { "Ошибка: \($0)" },
        errorDenied: "macOS не разрешает управлять питанием",
        errorUnsupported: "эта прошивка не поддерживается",
        limitOff: "Лимит выключен",
        holdingOnBattery: "Держу лимит: Mac питается от батареи",
        holding: "Зарядка остановлена на лимите",
        chargingTo: { "Заряжаю до \($0)%" },
        chargingToAdapter: { "Заряжаю до \($0)% (режим адаптера)" },
        saveFailed: "Не удалось сохранить настройки. Нажмите ниже «Установить или восстановить».",
        autostartFailed: { "Автозапуск: \($0)" },
        lowPowerFailed: "Не удалось переключить энергосбережение.",
        allowNotifications: "Разрешите уведомления: Системные настройки → Уведомления → FishCharge.",
        halfYes: "Да, включить энергосбережение",
        no: "Нет",
        halfBody: "Планируете долго работать от батареи? Могу включить энергосбережение.",
        limitReached: "Лимит зарядки достигнут",
        limitReachedBody: { "Заряд \($0)%. Лимит: \($1)%." },
        lowTitle: { "Батарея разряжена до \($0)%" },
        lowBody: "Подключите зарядное устройство.",
        askTitle: "Планируете долго работать от батареи?",
        askBody: "Режим энергосбережения продлит время работы.",
        askYes: "Да, включить",
        sectionCharging: "Зарядка",
        limitCharging: "Ограничивать зарядку",
        maxCharge: { "Максимальный заряд: \($0)%" },
        resumeGap: { "Возобновлять зарядку на \($0)% ниже лимита" },
        sectionPower: "Энергосбережение",
        askAtHalf: "Спрашивать о нём при 50% заряда",
        sectionNotifications: "Уведомления",
        notifyLimit: "Достигнут лимит зарядки",
        notifyLow: { "Заряд упал до \($0)%" },
        sectionGeneral: "Общие",
        language: "Язык",
        openAtLogin: "Запускать при входе в систему",
        showCharge: "Показывать заряд цифрами на значке",
        version: "Версия",
        setupTitle: { "Установить FishCharge \($0)?" },
        setupBody: "Программа скопируется в папку «Программы», а служба, которая управляет зарядкой, установится или обновится. macOS попросит пароль администратора.",
        setupInstall: "Установить",
        later: "Позже",
        setupPrompt: "FishCharge хочет установить службу зарядки.",
        setupFailed: "Установка не удалась",
        sectionService: "Служба зарядки",
        setupItem: "Установить или восстановить…",
        removeItem: "Удалить FishCharge…",
        removeTitle: "Удалить FishCharge?",
        removeBody: "Программа, служба зарядки и лимит будут удалены. Mac снова будет заряжаться как обычно.",
        removeConfirm: "Удалить",
        removePrompt: "FishCharge хочет удалить службу зарядки.",
        removeFailed: "Удалить не удалось",
        cancel: "Отмена"
    )
}

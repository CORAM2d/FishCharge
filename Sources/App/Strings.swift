import Foundation

// Языки программы и все её тексты. Новый язык: добавьте его в Language и заполните Strings,
// пропущенную строку найдёт компилятор. Тексты команд Telegram лежат в StringsRemote.swift.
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
    let nativeLowering: (Int) -> String
    let nativeHint: String
    let adapterHint: String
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
    let setupWaiting: String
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
    let sectionUpdates: String
    let updateMode: String
    let updateAuto: String
    let updateManual: String
    let updateAutoHint: String
    let updateManualHint: String
    let checkUpdates: String
    let installUpdate: (String) -> String
    let updateChecking: String
    let updateDownloading: (String) -> String
    let updateNone: (String) -> String
    let updateAvailable: (String) -> String
    let updateAskBody: String
    let updateWhatsNew: String
    let updateReady: (String) -> String
    let updateReadyBody: String
    let updateDone: (String) -> String
    let updateFailed: String
    let classicIcon: String
    let limitIs: (Int) -> String
    let telegramHint: String
    let telegramToken: String
    let telegramConnect: String
    let telegramChecking: String
    let telegramWaiting: String
    let telegramOpen: String
    let telegramSend: (String) -> String
    let telegramTest: String
    let telegramTestText: String
    let telegramDisconnect: String
    let sectionEnergy: String
    let energyInMenu: String
    let energyPeriod: String
    let energyToday: String
    let energyUsed: String
    let energyNoData: String
    let energyAsleep: (String) -> String
    let energySince: (String) -> String
    let energyHint: String
    let energyUnavailable: String
    let energyCalendarHint: String
    let energyDone: String
    let energyMenu: (String, String) -> String
    let unitWh: String
    let unitKWh: String
    let iconNoRoom: String
    let iconSwitchedOff: String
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
        nativeLowering: { "macOS is lowering the charge to \($0)%" },
        nativeHint: "The limit is held by macOS itself: the Mac stays on mains power, and the limit also works during sleep. Charging resumes when the charge drops by more than 5%.",
        adapterHint: "Below 80%, macOS does not let apps stop charging, so at the limit the Mac runs on battery. Choose 80% or more to stay on mains power.",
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
        setupWaiting: "Enter the administrator password in the macOS window. Installation then takes a few seconds. If that window does not appear within a minute, restart your Mac and open FishCharge again.",
        setupInstall: "Install",
        later: "Later",
        setupPrompt: "FishCharge wants to install the charging service.",
        setupFailed: "Installation failed",
        sectionService: "Charging Service",
        setupItem: "Install or Repair…",
        removeItem: "Uninstall FishCharge…",
        removeTitle: "Uninstall FishCharge?",
        removeBody: "The app, the charging service, the charge limit and the energy records will be removed. Your Mac will charge as usual.",
        removeConfirm: "Uninstall",
        removePrompt: "FishCharge wants to remove the charging service.",
        removeFailed: "Could not uninstall",
        cancel: "Cancel",
        sectionUpdates: "Updates",
        updateMode: "Update FishCharge",
        updateAuto: "Automatically",
        updateManual: "Manually",
        updateAutoHint: "Checks GitHub at every start and once a day, and installs new versions. If the charging service has changed, macOS will ask for a password.",
        updateManualHint: "FishCharge looks for new versions only when you click the button.",
        checkUpdates: "Check for Updates…",
        installUpdate: { "Install Version \($0)…" },
        updateChecking: "Checking for updates…",
        updateDownloading: { "Downloading version \($0)…" },
        updateNone: { "FishCharge \($0) is the latest version" },
        updateAvailable: { "Version \($0) is available" },
        updateAskBody: "FishCharge will download it from GitHub, verify it and restart. macOS may ask for an administrator password.",
        updateWhatsNew: "What’s New",
        updateReady: { "Version \($0) is ready to install" },
        updateReadyBody: "A password is needed. Click to install.",
        updateDone: { "FishCharge updated to version \($0)" },
        updateFailed: "Could not update",
        classicIcon: "Classic icon without the fish",
        limitIs: { "Charge limit: \($0)%" },
        telegramHint: "Get a copy of every notification in Telegram through your own bot. Create a bot with @BotFather, paste its token here, click Connect, then press Start in Telegram.",
        telegramToken: "Bot token",
        telegramConnect: "Connect",
        telegramChecking: "Checking the token…",
        telegramWaiting: "Press Start in Telegram. Waiting for up to 5 minutes…",
        telegramOpen: "Open Telegram",
        telegramSend: { "Send notifications through @\($0)" },
        telegramTest: "Send a Test Message",
        telegramTestText: "FishCharge is connected. Notifications will arrive here.",
        telegramDisconnect: "Disconnect",
        sectionEnergy: "Energy Use",
        energyInMenu: "Show in the menu",
        energyPeriod: "Period",
        energyToday: "Today",
        energyUsed: "Used by the Mac",
        energyNoData: "no data",
        energyAsleep: { "Including about \($0) during sleep on battery (estimate)" },
        energySince: { "Recorded since \($0)" },
        energyHint: "Counted while FishCharge is running, on battery and on the charger. Adapter losses, battery charging and sleep on the charger are not included.",
        energyUnavailable: "This Mac does not report its power right now.",
        energyCalendarHint: "Click a day, or drag across several days.",
        energyDone: "Done",
        energyMenu: { "Energy, \($1): \($0)" },
        unitWh: "Wh",
        unitKWh: "kWh",
        iconNoRoom: "There is no room for the FishCharge icon in the menu bar. Quit other apps that show icons there and it will appear. To open this window again, just open FishCharge once more.",
        iconSwitchedOff: "The FishCharge icon is switched off in the menu bar. Turn it on in System Settings → Menu Bar. To open this window again, just open FishCharge once more."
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
        nativeLowering: { "macOS obniża poziom naładowania do \($0)%" },
        nativeHint: "Limitu pilnuje sam macOS: Mac pozostaje na zasilaniu sieciowym, a limit działa też podczas uśpienia. Ładowanie wznawia się, gdy poziom spadnie o więcej niż 5%.",
        adapterHint: "Poniżej 80% macOS nie pozwala aplikacjom zatrzymać ładowania, więc na limicie Mac korzysta z baterii. Wybierz co najmniej 80%, aby pozostać na zasilaniu sieciowym.",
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
        setupWaiting: "Wpisz hasło administratora w oknie macOS. Potem instalacja potrwa kilka sekund. Jeśli to okno nie pojawi się w ciągu minuty, uruchom Maca ponownie i znów otwórz FishCharge.",
        setupInstall: "Zainstaluj",
        later: "Później",
        setupPrompt: "FishCharge chce zainstalować usługę ładowania.",
        setupFailed: "Instalacja nie powiodła się",
        sectionService: "Usługa ładowania",
        setupItem: "Zainstaluj lub napraw…",
        removeItem: "Odinstaluj FishCharge…",
        removeTitle: "Odinstalować FishCharge?",
        removeBody: "Aplikacja, usługa ładowania, limit i dane o zużyciu energii zostaną usunięte. Mac będzie ładować się jak zwykle.",
        removeConfirm: "Odinstaluj",
        removePrompt: "FishCharge chce usunąć usługę ładowania.",
        removeFailed: "Nie udało się odinstalować",
        cancel: "Anuluj",
        sectionUpdates: "Uaktualnienia",
        updateMode: "Uaktualnianie FishCharge",
        updateAuto: "Automatycznie",
        updateManual: "Ręcznie",
        updateAutoHint: "Sprawdza GitHub przy każdym uruchomieniu i raz dziennie oraz instaluje nowe wersje. Jeśli zmieniła się usługa ładowania, macOS poprosi o hasło.",
        updateManualHint: "FishCharge szuka nowych wersji tylko po kliknięciu przycisku.",
        checkUpdates: "Sprawdź uaktualnienia…",
        installUpdate: { "Zainstaluj wersję \($0)…" },
        updateChecking: "Sprawdzanie uaktualnień…",
        updateDownloading: { "Pobieranie wersji \($0)…" },
        updateNone: { "FishCharge \($0) to najnowsza wersja" },
        updateAvailable: { "Dostępna jest wersja \($0)" },
        updateAskBody: "FishCharge pobierze ją z GitHuba, sprawdzi i uruchomi się ponownie. macOS może poprosić o hasło administratora.",
        updateWhatsNew: "Co nowego",
        updateReady: { "Wersja \($0) jest gotowa do instalacji" },
        updateReadyBody: "Potrzebne jest hasło. Kliknij, aby zainstalować.",
        updateDone: { "FishCharge uaktualniono do wersji \($0)" },
        updateFailed: "Nie udało się uaktualnić",
        classicIcon: "Klasyczna ikona bez rybki",
        limitIs: { "Limit ładowania: \($0)%" },
        telegramHint: "Otrzymuj kopię każdego powiadomienia w Telegramie przez własnego bota. Utwórz bota w @BotFather, wklej tu jego token, kliknij Połącz, a potem naciśnij Start w Telegramie.",
        telegramToken: "Token bota",
        telegramConnect: "Połącz",
        telegramChecking: "Sprawdzanie tokenu…",
        telegramWaiting: "Naciśnij Start w Telegramie. Czekam do 5 minut…",
        telegramOpen: "Otwórz Telegram",
        telegramSend: { "Wysyłaj powiadomienia przez @\($0)" },
        telegramTest: "Wyślij wiadomość testową",
        telegramTestText: "FishCharge jest połączony. Powiadomienia będą przychodzić tutaj.",
        telegramDisconnect: "Odłącz",
        sectionEnergy: "Zużycie energii",
        energyInMenu: "Pokazuj w menu",
        energyPeriod: "Okres",
        energyToday: "Dzisiaj",
        energyUsed: "Zużycie Maca",
        energyNoData: "brak danych",
        energyAsleep: { "W tym około \($0) podczas snu na baterii (szacunek)" },
        energySince: { "Dane od \($0)" },
        energyHint: "Liczone, gdy FishCharge działa, na baterii i na ładowarce. Bez strat zasilacza, ładowania baterii i snu na ładowarce.",
        energyUnavailable: "Ten Mac nie podaje teraz poboru mocy.",
        energyCalendarHint: "Kliknij dzień lub przeciągnij przez kilka dni.",
        energyDone: "Gotowe",
        energyMenu: { "Energia, \($1): \($0)" },
        unitWh: "Wh",
        unitKWh: "kWh",
        iconNoRoom: "Ikona FishCharge nie mieści się na pasku menu. Zamknij inne aplikacje, które mają tam ikony, a się pojawi. Aby znów otworzyć to okno, uruchom FishCharge jeszcze raz.",
        iconSwitchedOff: "Ikona FishCharge jest wyłączona na pasku menu. Włącz ją w sekcji Ustawienia systemowe → Pasek menu. Aby znów otworzyć to okno, uruchom FishCharge jeszcze raz."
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
        nativeLowering: { "macOS está bajando la carga al \($0) %" },
        nativeHint: "El propio macOS mantiene el límite: el Mac sigue usando la corriente y el límite también funciona en reposo. La carga se reanuda cuando baja más de un 5 %.",
        adapterHint: "Por debajo del 80 %, macOS no permite que las apps detengan la carga, así que al llegar al límite el Mac usa la batería. Elige 80 % o más para seguir con la corriente.",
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
        setupWaiting: "Escribe la contraseña de administrador en la ventana de macOS. Después, la instalación tarda unos segundos. Si esa ventana no aparece en un minuto, reinicia el Mac y abre FishCharge otra vez.",
        setupInstall: "Instalar",
        later: "Más tarde",
        setupPrompt: "FishCharge quiere instalar el servicio de carga.",
        setupFailed: "No se pudo instalar",
        sectionService: "Servicio de carga",
        setupItem: "Instalar o reparar…",
        removeItem: "Desinstalar FishCharge…",
        removeTitle: "¿Desinstalar FishCharge?",
        removeBody: "Se eliminarán la app, el servicio de carga, el límite y los datos de consumo. El Mac se cargará como siempre.",
        removeConfirm: "Desinstalar",
        removePrompt: "FishCharge quiere eliminar el servicio de carga.",
        removeFailed: "No se pudo desinstalar",
        cancel: "Cancelar",
        sectionUpdates: "Actualizaciones",
        updateMode: "Actualizar FishCharge",
        updateAuto: "Automáticamente",
        updateManual: "Manualmente",
        updateAutoHint: "Comprueba GitHub en cada inicio y una vez al día, e instala las versiones nuevas. Si el servicio de carga ha cambiado, macOS pedirá una contraseña.",
        updateManualHint: "FishCharge busca versiones nuevas solo cuando pulsas el botón.",
        checkUpdates: "Buscar actualizaciones…",
        installUpdate: { "Instalar la versión \($0)…" },
        updateChecking: "Buscando actualizaciones…",
        updateDownloading: { "Descargando la versión \($0)…" },
        updateNone: { "FishCharge \($0) es la última versión" },
        updateAvailable: { "La versión \($0) está disponible" },
        updateAskBody: "FishCharge la descargará de GitHub, la verificará y se reiniciará. macOS puede pedir una contraseña de administrador.",
        updateWhatsNew: "Novedades",
        updateReady: { "La versión \($0) está lista para instalarse" },
        updateReadyBody: "Se necesita una contraseña. Haz clic para instalar.",
        updateDone: { "FishCharge se ha actualizado a la versión \($0)" },
        updateFailed: "No se pudo actualizar",
        classicIcon: "Icono clásico sin el pez",
        limitIs: { "Límite de carga: \($0) %" },
        telegramHint: "Recibe una copia de cada notificación en Telegram con tu propio bot. Crea un bot con @BotFather, pega aquí su token, haz clic en Conectar y pulsa Iniciar en Telegram.",
        telegramToken: "Token del bot",
        telegramConnect: "Conectar",
        telegramChecking: "Comprobando el token…",
        telegramWaiting: "Pulsa Iniciar en Telegram. Esperando hasta 5 minutos…",
        telegramOpen: "Abrir Telegram",
        telegramSend: { "Enviar notificaciones con @\($0)" },
        telegramTest: "Enviar un mensaje de prueba",
        telegramTestText: "FishCharge está conectado. Las notificaciones llegarán aquí.",
        telegramDisconnect: "Desconectar",
        sectionEnergy: "Consumo de energía",
        energyInMenu: "Mostrar en el menú",
        energyPeriod: "Periodo",
        energyToday: "Hoy",
        energyUsed: "Consumo del Mac",
        energyNoData: "sin datos",
        energyAsleep: { "Incluye unos \($0) en reposo con batería (estimación)" },
        energySince: { "Datos desde el \($0)" },
        energyHint: "Se cuenta mientras FishCharge está abierto, con batería y con cargador. No incluye las pérdidas del adaptador, la carga de la batería ni el reposo con cargador.",
        energyUnavailable: "Este Mac no informa ahora de su potencia.",
        energyCalendarHint: "Haz clic en un día o arrastra sobre varios.",
        energyDone: "Listo",
        energyMenu: { "Energía, \($1): \($0)" },
        unitWh: "Wh",
        unitKWh: "kWh",
        iconNoRoom: "El icono de FishCharge no cabe en la barra de menús. Cierra otras apps que tengan iconos allí y aparecerá. Para volver a abrir esta ventana, abre FishCharge otra vez.",
        iconSwitchedOff: "El icono de FishCharge está desactivado en la barra de menús. Actívalo en Ajustes del Sistema → Barra de menús. Para volver a abrir esta ventana, abre FishCharge otra vez."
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
        nativeLowering: { "macOSが充電残量を\($0)%まで下げています" },
        nativeHint: "上限はmacOSが管理します。Macは電源アダプタで動作し続け、スリープ中も上限が有効です。残量が5%より多く下がると充電を再開します。",
        adapterHint: "80%未満ではmacOSがアプリによる充電停止を許可しないため、上限に達するとMacはバッテリーで動作します。電源アダプタのまま使うには80%以上を選んでください。",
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
        setupWaiting: "macOSのウインドウに管理者のパスワードを入力してください。その後、インストールは数秒で終わります。1分たってもウインドウが表示されない場合は、Macを再起動してFishChargeをもう一度開いてください。",
        setupInstall: "インストール",
        later: "あとで",
        setupPrompt: "FishChargeが充電サービスをインストールしようとしています。",
        setupFailed: "インストールできませんでした",
        sectionService: "充電サービス",
        setupItem: "インストールまたは修復…",
        removeItem: "FishChargeをアンインストール…",
        removeTitle: "FishChargeをアンインストールしますか？",
        removeBody: "アプリ、充電サービス、上限の設定、消費電力量の記録が削除されます。Macは通常どおり充電されます。",
        removeConfirm: "アンインストール",
        removePrompt: "FishChargeが充電サービスを削除しようとしています。",
        removeFailed: "アンインストールできませんでした",
        cancel: "キャンセル",
        sectionUpdates: "アップデート",
        updateMode: "FishChargeのアップデート",
        updateAuto: "自動",
        updateManual: "手動",
        updateAutoHint: "起動するたびに、その後は1日1回GitHubを確認し、新しいバージョンをインストールします。充電サービスに変更がある場合は、macOSがパスワードを求めます。",
        updateManualHint: "ボタンをクリックしたときだけ新しいバージョンを確認します。",
        checkUpdates: "アップデートを確認…",
        installUpdate: { "バージョン\($0)をインストール…" },
        updateChecking: "アップデートを確認中…",
        updateDownloading: { "バージョン\($0)をダウンロード中…" },
        updateNone: { "FishCharge \($0)は最新バージョンです" },
        updateAvailable: { "バージョン\($0)を利用できます" },
        updateAskBody: "GitHubからダウンロードして検証し、再起動します。macOSが管理者のパスワードを求める場合があります。",
        updateWhatsNew: "新機能",
        updateReady: { "バージョン\($0)をインストールできます" },
        updateReadyBody: "パスワードが必要です。クリックしてインストールします。",
        updateDone: { "FishChargeをバージョン\($0)にアップデートしました" },
        updateFailed: "アップデートできませんでした",
        classicIcon: "魚なしのクラシックアイコン",
        limitIs: { "充電の上限：\($0)%" },
        telegramHint: "自分のボットを使って、すべての通知のコピーをTelegramで受け取れます。@BotFatherでボットを作成し、トークンをここに貼り付けて「接続」をクリックし、Telegramで「開始」を押してください。",
        telegramToken: "ボットのトークン",
        telegramConnect: "接続",
        telegramChecking: "トークンを確認中…",
        telegramWaiting: "Telegramで「開始」を押してください。最長5分間待ちます…",
        telegramOpen: "Telegramを開く",
        telegramSend: { "@\($0)で通知を送信" },
        telegramTest: "テストメッセージを送信",
        telegramTestText: "FishChargeが接続されました。通知はここに届きます。",
        telegramDisconnect: "接続を解除",
        sectionEnergy: "消費電力量",
        energyInMenu: "メニューに表示",
        energyPeriod: "期間",
        energyToday: "今日",
        energyUsed: "Macの消費量",
        energyNoData: "データなし",
        energyAsleep: { "うちバッテリーでのスリープ中：約\($0)（推定）" },
        energySince: { "記録開始：\($0)" },
        energyHint: "FishChargeの実行中に、バッテリー使用時も充電器接続時も計測します。アダプタの損失、バッテリーの充電、充電器接続中のスリープは含みません。",
        energyUnavailable: "このMacは現在、電力を報告していません。",
        energyCalendarHint: "1日をクリックするか、複数の日をドラッグしてください。",
        energyDone: "完了",
        energyMenu: { "消費電力量（\($1)）：\($0)" },
        unitWh: "Wh",
        unitKWh: "kWh",
        iconNoRoom: "メニューバーにFishChargeのアイコンを表示する場所がありません。アイコンを表示しているほかのアプリを終了すると表示されます。このウインドウは、FishChargeをもう一度開くと表示できます。",
        iconSwitchedOff: "メニューバーのFishChargeのアイコンがオフになっています。「システム設定」→「メニューバー」でオンにしてください。このウインドウは、FishChargeをもう一度開くと表示できます。"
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
        quit: "Завершить",
        helperSilent: "Служба зарядки не отвечает — лимит не действует",
        error: { "Ошибка: \($0)" },
        errorDenied: "macOS не разрешает управлять питанием",
        errorUnsupported: "эта прошивка не поддерживается",
        limitOff: "Лимит выключен",
        holdingOnBattery: "Держу лимит: Mac питается от батареи",
        holding: "Зарядка остановлена на лимите",
        chargingTo: { "Заряжаю до \($0)%" },
        chargingToAdapter: { "Заряжаю до \($0)% (режим адаптера)" },
        nativeLowering: { "macOS снижает заряд до \($0)%" },
        nativeHint: "Лимит держит сама macOS: Mac остаётся на питании от сети, лимит действует и во сне. Зарядка возобновится, когда заряд упадёт больше чем на 5%.",
        adapterHint: "Ниже 80% macOS не даёт программам остановить зарядку, поэтому на лимите Mac работает от батареи. Чтобы он оставался на питании от сети, выберите 80% или больше.",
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
        setupWaiting: "Введите пароль администратора в окне macOS, после этого установка займёт несколько секунд. Если окно не появится за минуту, перезагрузите Mac и снова откройте FishCharge.",
        setupInstall: "Установить",
        later: "Позже",
        setupPrompt: "FishCharge хочет установить службу зарядки.",
        setupFailed: "Установка не удалась",
        sectionService: "Служба зарядки",
        setupItem: "Установить или восстановить…",
        removeItem: "Удалить FishCharge…",
        removeTitle: "Удалить FishCharge?",
        removeBody: "Программа, служба зарядки, лимит и данные об энергопотреблении будут удалены. Mac снова будет заряжаться как обычно.",
        removeConfirm: "Удалить",
        removePrompt: "FishCharge хочет удалить службу зарядки.",
        removeFailed: "Удалить не удалось",
        cancel: "Отмена",
        sectionUpdates: "Обновления",
        updateMode: "Обновлять FishCharge",
        updateAuto: "Автоматически",
        updateManual: "Вручную",
        updateAutoHint: "Проверяет GitHub при каждом запуске и раз в день и устанавливает новые версии. Если изменилась служба зарядки, macOS попросит пароль.",
        updateManualHint: "FishCharge ищет новые версии только по нажатию кнопки.",
        checkUpdates: "Проверить обновления…",
        installUpdate: { "Установить версию \($0)…" },
        updateChecking: "Проверяю обновления…",
        updateDownloading: { "Скачиваю версию \($0)…" },
        updateNone: { "FishCharge \($0) — последняя версия" },
        updateAvailable: { "Доступна версия \($0)" },
        updateAskBody: "Программа скачает её с GitHub, проверит и перезапустится. macOS может попросить пароль администратора.",
        updateWhatsNew: "Что нового",
        updateReady: { "Версия \($0) готова к установке" },
        updateReadyBody: "Нужен пароль. Нажмите, чтобы установить.",
        updateDone: { "FishCharge обновлён до версии \($0)" },
        updateFailed: "Обновить не удалось",
        classicIcon: "Классический значок без рыбки",
        limitIs: { "Лимит зарядки: \($0)%" },
        telegramHint: "Копии всех уведомлений будут приходить в Telegram через вашего собственного бота. Создайте бота в @BotFather, вставьте сюда его токен, нажмите «Подключить», а затем «Запустить» в Telegram.",
        telegramToken: "Токен бота",
        telegramConnect: "Подключить",
        telegramChecking: "Проверяю токен…",
        telegramWaiting: "Нажмите «Запустить» в Telegram. Жду до 5 минут…",
        telegramOpen: "Открыть Telegram",
        telegramSend: { "Отправлять уведомления через @\($0)" },
        telegramTest: "Отправить проверочное сообщение",
        telegramTestText: "FishCharge подключён. Уведомления будут приходить сюда.",
        telegramDisconnect: "Отключить",
        sectionEnergy: "Учет энергопотребления",
        energyInMenu: "Показывать в меню",
        energyPeriod: "Период",
        energyToday: "Сегодня",
        energyUsed: "Потребление Mac",
        energyNoData: "нет данных",
        energyAsleep: { "Из них во сне от батареи примерно \($0) (оценка)" },
        energySince: { "Данные собираются с \($0)" },
        energyHint: "Считается, пока FishCharge запущен, от батареи и от сети. Потери адаптера, зарядка батареи и сон от сети не входят.",
        energyUnavailable: "Этот Mac сейчас не сообщает свою мощность.",
        energyCalendarHint: "Щелкните день или проведите мышью по нескольким дням.",
        energyDone: "Готово",
        energyMenu: { "Энергия, \($1): \($0)" },
        unitWh: "Вт·ч",
        unitKWh: "кВт·ч",
        iconNoRoom: "Значок FishCharge не поместился в строке меню. Закройте другие программы со значками, и он появится. Чтобы снова открыть это окно, запустите FishCharge ещё раз.",
        iconSwitchedOff: "Значок FishCharge выключен в строке меню. Включите его в «Системные настройки» → «Строка меню». Чтобы снова открыть это окно, запустите FishCharge ещё раз."
    )
}

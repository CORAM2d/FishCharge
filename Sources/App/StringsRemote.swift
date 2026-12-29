import Foundation

// Тексты управления через Telegram на всех языках программы. Остальные тексты в Strings.swift.
struct RemoteStrings {
    let control: String
    let controlHint: String
    let stayAwake: String
    let stayAwakeHint: String
    let botIsTaken: String
    let updateWaits: String
    let status: String
    let lowPowerOn: String
    let lowPowerOff: String
    let limit: String
    let lock: String
    let screenOff: String
    let screenOn: String
    let shutdown: String
    let help: String
    let welcome: String
    let stopped: String
    let missed: (String) -> String
    let pressAgain: String
    let lowPowerIsOn: String
    let lowPowerIsOff: String
    let limitAsk: String
    let limitSet: (Int) -> String
    let fullOnce: String
    let fullActive: String
    let fullStarted: String
    let fullWaiting: String
    let locked: String
    let lockFailed: String
    let screenIsOff: String
    let screenOffFailed: String
    let screenIsOn: String
    let screenOnFailed: String
    let lidIsClosed: String
    let shutdownAsk: (String) -> String
    let shutdownYes: String
    let shutdownSoon: (Int) -> String
    let shutdownCancelled: String
    let shutdownNow: String
    let shutdownRuns: String
    let shutdownSlept: String
    let shutdownDenied: String
    let shutdownBlocked: (String) -> String
    let shutdownFailed: String
    let forceAsk: String
    let forceYes: String
    let forceNo: String
    let timeLeft: (String) -> String
    let timeLeftUnknown: String
    let chargerOn: String
    let chargerOff: String
    let onMains: (String) -> String
    let onBattery: (String) -> String
    let screenLit: (String) -> String
    let screenDark: (String) -> String
    let isLocked: String
    let isUnlocked: String
    let untouched: (String) -> String
    let atLeast: (String) -> String
    let underMinute: String
    let usesNow: (String) -> String
    let energyToday: (String) -> String
    let adapter: (String) -> String
    let intoBattery: (String) -> String
    let battery: String
    let capacity: (Int) -> String
    let cycles: (Int) -> String
    let cpu: (String) -> String
    let memory: (String, String) -> String
    let memoryIsTight: String
    let disk: (String, String) -> String
    let heatNormal: String
    let heatFair: String
    let heatSerious: String
    let heatCritical: String
    let keepsAwake: (String) -> String
    let nothingKeepsAwake: String
    let openPrograms: (String) -> String
    let heaviest: String
    let usage: (String, String) -> String
    let usageNote: String

    /// Название команды для кнопки и меню бота.
    func title(_ command: RemoteCommand) -> String {
        switch command {
        case .status: return status
        case .lowPowerOn: return lowPowerOn
        case .lowPowerOff: return lowPowerOff
        case .limit: return limit
        case .lock: return lock
        case .screenOff: return screenOff
        case .screenOn: return screenOn
        case .shutdown: return shutdown
        case .help: return help
        }
    }
}

extension Language {
    var remote: RemoteStrings {
        switch self {
        case .en: return .en
        case .pl: return .pl
        case .es: return .es
        case .ja: return .ja
        case .ru: return .ru
        }
    }
}

extension RemoteStrings {
    static let en = RemoteStrings(
        control: "Control this Mac from Telegram",
        controlHint: "Status, Low Power Mode, charge limit, lock, screen and shutdown. The bot obeys only your chat, so anyone who can open your Telegram can use it.",
        stayAwake: "Stay awake while the charger is connected",
        stayAwakeHint: "The bot cannot answer while the Mac sleeps. With the lid closed, the Mac usually sleeps anyway.",
        botIsTaken: "another Mac or program is already receiving commands of this bot. Create a separate bot for each Mac.",
        updateWaits: "While control from Telegram is on, updates are not installed automatically. Install this one on the Mac: macOS may then ask for access to the bot token, and the bot stays silent until you answer.",
        status: "Status",
        lowPowerOn: "Low Power On",
        lowPowerOff: "Low Power Off",
        limit: "Charge Limit",
        lock: "Lock",
        screenOff: "Screen Off",
        screenOn: "Screen On",
        shutdown: "Shut Down Mac",
        help: "Show the buttons",
        welcome: "Your Mac is listening. Use the buttons below or the command menu.",
        stopped: "Control from Telegram is off. You can turn it on again in FishCharge settings on your Mac.",
        missed: { "The Mac was asleep or offline, so these late commands were not carried out: \($0). Send them again if you still need them." },
        pressAgain: "This button is out of date. Send the command again.",
        lowPowerIsOn: "Low Power Mode is on",
        lowPowerIsOff: "Low Power Mode is off",
        limitAsk: "Choose the limit:",
        limitSet: { "Charge limit is now \($0)%" },
        fullOnce: "To 100% once",
        fullActive: "Charging to 100% once",
        fullStarted: "Charging to 100% once. The limit will return after that or when you unplug the charger.",
        fullWaiting: "The charger is not connected. If you connect it within 24 hours, the Mac will charge to 100% once.",
        locked: "The Mac is locked",
        lockFailed: "macOS did not lock the Mac. Check that a password is set for the user.",
        screenIsOff: "The screen is off. With the lid open, the Mac will stay awake for another hour so you can reach it.",
        screenOffFailed: "The screen did not turn off",
        screenIsOn: "The screen is on. If the Mac is locked, the password has to be entered on it.",
        screenOnFailed: "The screen did not turn on",
        lidIsClosed: "The lid is closed, so the screen cannot turn on",
        shutdownAsk: { "Shut down “\($0)”? You will not be able to turn it on from Telegram." },
        shutdownYes: "Shut Down",
        shutdownSoon: { "Shutting down in \($0) seconds" },
        shutdownCancelled: "The Mac stays on",
        shutdownNow: "Shutting down…",
        shutdownRuns: "The Mac is already shutting down",
        shutdownSlept: "The Mac fell asleep during the countdown, so it was not shut down",
        shutdownDenied: "macOS did not let FishCharge shut down the Mac. Allow it on the Mac: System Settings → Privacy & Security → Automation → FishCharge.",
        shutdownBlocked: { "The Mac is still on. These programs did not close: \($0). One of them may be asking about an unsaved document." },
        shutdownFailed: "The Mac is still on: macOS did not shut it down",
        forceAsk: "Shut down anyway? Unsaved changes will be lost.",
        forceYes: "Shut Down, Lose Unsaved",
        forceNo: "Leave It On",
        timeLeft: { "about \($0) left" },
        timeLeftUnknown: "macOS is still estimating the time left",
        chargerOn: "Charger connected",
        chargerOff: "Charger disconnected",
        onMains: { "on mains power for \($0)" },
        onBattery: { "on battery for \($0)" },
        screenLit: { "Screen has been on for \($0)" },
        screenDark: { "Screen has been off for \($0)" },
        isLocked: "Locked",
        isUnlocked: "Not locked",
        untouched: { "untouched for \($0)" },
        atLeast: { "at least \($0)" },
        underMinute: "less than a minute",
        usesNow: { "Using \($0) W now" },
        energyToday: { "\($0) today" },
        adapter: { "\($0) W adapter" },
        intoBattery: { "\($0) W into the battery" },
        battery: "Battery",
        capacity: { "\($0)% of its original capacity" },
        cycles: { "cycles: \($0)" },
        cpu: { "Processor: \($0)%" },
        memory: { "Memory: \($0) of \($1) GB used" },
        memoryIsTight: "running low",
        disk: { "Disk: \($0) of \($1) GB free" },
        heatNormal: "No overheating",
        heatFair: "Slightly warm",
        heatSerious: "Hot, macOS is slowing it down",
        heatCritical: "Critically hot",
        keepsAwake: { "Preventing sleep: \($0)" },
        nothingKeepsAwake: "No program is preventing sleep",
        openPrograms: { "Open: \($0)" },
        heaviest: "Heaviest programs",
        usage: { "processor \($0)%, energy \($1)" },
        usageNote: "Here 100% is one fully busy core. Energy is a relative macOS estimate, not watts."
    )

    static let pl = RemoteStrings(
        control: "Steruj tym Makiem z Telegrama",
        controlHint: "Stan, tryb niskiego zużycia energii, limit ładowania, blokada, ekran i wyłączanie. Bot słucha tylko Twojego czatu, więc skorzysta z niego każdy, kto otworzy Twój Telegram.",
        stayAwake: "Nie usypiaj, gdy ładowarka jest podłączona",
        stayAwakeHint: "Gdy Mac śpi, bot nie odpowiada. Z zamkniętą pokrywą Mac zwykle i tak zasypia.",
        botIsTaken: "polecenia tego bota odbiera już inny Mac lub program. Utwórz osobnego bota dla każdego Maca.",
        updateWaits: "Gdy sterowanie z Telegrama jest włączone, uaktualnienia nie instalują się same. Zainstaluj to na Macu: macOS może potem zapytać o dostęp do tokenu bota, a do czasu odpowiedzi bot milczy.",
        status: "Stan",
        lowPowerOn: "Oszczędzanie: włącz",
        lowPowerOff: "Oszczędzanie: wyłącz",
        limit: "Limit ładowania",
        lock: "Zablokuj",
        screenOff: "Wyłącz ekran",
        screenOn: "Włącz ekran",
        shutdown: "Wyłącz Maca",
        help: "Pokaż przyciski",
        welcome: "Mac czeka na polecenia. Użyj przycisków poniżej albo menu poleceń.",
        stopped: "Sterowanie z Telegrama jest wyłączone. Możesz je włączyć ponownie w ustawieniach FishCharge na Macu.",
        missed: { "Mac spał albo był offline, więc spóźnione polecenia nie zostały wykonane: \($0). Wyślij je ponownie, jeśli nadal są potrzebne." },
        pressAgain: "Ten przycisk jest już nieaktualny. Wyślij polecenie ponownie.",
        lowPowerIsOn: "Tryb niskiego zużycia energii jest włączony",
        lowPowerIsOff: "Tryb niskiego zużycia energii jest wyłączony",
        limitAsk: "Wybierz limit:",
        limitSet: { "Limit ładowania to teraz \($0)%" },
        fullOnce: "Raz do 100%",
        fullActive: "Jednorazowe ładowanie do 100%",
        fullStarted: "Ładuję raz do 100%. Potem albo po odłączeniu ładowarki limit wróci.",
        fullWaiting: "Ładowarka nie jest podłączona. Jeśli podłączysz ją w ciągu 24 godzin, Mac naładuje się raz do 100%.",
        locked: "Mac jest zablokowany",
        lockFailed: "macOS nie zablokował Maca. Sprawdź, czy użytkownik ma ustawione hasło.",
        screenIsOff: "Ekran jest wyłączony. Przy otwartej pokrywie Mac nie zaśnie jeszcze przez godzinę, żeby odbierać polecenia.",
        screenOffFailed: "Nie udało się wyłączyć ekranu",
        screenIsOn: "Ekran jest włączony. Jeśli Mac jest zablokowany, hasło trzeba wpisać na nim.",
        screenOnFailed: "Nie udało się włączyć ekranu",
        lidIsClosed: "Pokrywa jest zamknięta, więc ekran się nie włączy",
        shutdownAsk: { "Wyłączyć „\($0)”? Nie da się go potem włączyć z Telegrama." },
        shutdownYes: "Wyłącz",
        shutdownSoon: { "Wyłączenie za \($0) sekund" },
        shutdownCancelled: "Mac pozostaje włączony",
        shutdownNow: "Wyłączam…",
        shutdownRuns: "Mac już się wyłącza",
        shutdownSlept: "Mac zasnął podczas odliczania, więc nie został wyłączony",
        shutdownDenied: "macOS nie pozwolił FishCharge wyłączyć Maca. Zezwól na to na Macu: Ustawienia systemowe → Prywatność i ochrona → Automatyzacja → FishCharge.",
        shutdownBlocked: { "Mac nadal jest włączony. Te programy się nie zamknęły: \($0). Któryś może pytać o niezapisany dokument." },
        shutdownFailed: "Mac nadal jest włączony: macOS go nie wyłączył",
        forceAsk: "Wyłączyć mimo to? Niezapisane zmiany przepadną.",
        forceYes: "Wyłącz bez zapisywania",
        forceNo: "Zostaw włączony",
        timeLeft: { "wystarczy na około \($0)" },
        timeLeftUnknown: "macOS jeszcze szacuje pozostały czas",
        chargerOn: "Ładowarka podłączona",
        chargerOff: "Ładowarka odłączona",
        onMains: { "praca z sieci: \($0)" },
        onBattery: { "praca na baterii: \($0)" },
        screenLit: { "Ekran włączony od: \($0)" },
        screenDark: { "Ekran wyłączony od: \($0)" },
        isLocked: "Zablokowany",
        isUnlocked: "Niezablokowany",
        untouched: { "nieużywany: \($0)" },
        atLeast: { "co najmniej \($0)" },
        underMinute: "mniej niż minuta",
        usesNow: { "Teraz zużywa \($0) W" },
        energyToday: { "dzisiaj \($0)" },
        adapter: { "Zasilacz \($0) W" },
        intoBattery: { "do baterii \($0) W" },
        battery: "Bateria",
        capacity: { "\($0)% pierwotnej pojemności" },
        cycles: { "cykle: \($0)" },
        cpu: { "Procesor: \($0)%" },
        memory: { "Pamięć: zajęte \($0) z \($1) GB" },
        memoryIsTight: "zaczyna jej brakować",
        disk: { "Dysk: wolne \($0) z \($1) GB" },
        heatNormal: "Bez przegrzewania",
        heatFair: "Lekko nagrzany",
        heatSerious: "Gorący, macOS go spowalnia",
        heatCritical: "Krytycznie gorący",
        keepsAwake: { "Nie pozwalają zasnąć: \($0)" },
        nothingKeepsAwake: "Żaden program nie blokuje uśpienia",
        openPrograms: { "Otwarte: \($0)" },
        heaviest: "Najbardziej obciążające programy",
        usage: { "procesor \($0)%, energia \($1)" },
        usageNote: "Tutaj 100% to jeden w pełni zajęty rdzeń. Energia to względna ocena macOS, a nie waty."
    )

    static let es = RemoteStrings(
        control: "Controlar este Mac desde Telegram",
        controlHint: "Estado, modo de bajo consumo, límite de carga, bloqueo, pantalla y apagado. El bot solo obedece a tu chat, así que podrá usarlo cualquiera que abra tu Telegram.",
        stayAwake: "No entrar en reposo con el cargador conectado",
        stayAwakeHint: "El bot no puede responder mientras el Mac está en reposo. Con la tapa cerrada, el Mac suele entrar en reposo de todos modos.",
        botIsTaken: "otro Mac o programa ya recibe las órdenes de este bot. Crea un bot distinto para cada Mac.",
        updateWaits: "Con el control desde Telegram activado, las actualizaciones no se instalan solas. Instala esta en el Mac: después macOS puede pedir acceso al token del bot, y el bot no responderá hasta que contestes.",
        status: "Estado",
        lowPowerOn: "Bajo consumo: activar",
        lowPowerOff: "Bajo consumo: desactivar",
        limit: "Límite de carga",
        lock: "Bloquear",
        screenOff: "Apagar pantalla",
        screenOn: "Encender pantalla",
        shutdown: "Apagar el Mac",
        help: "Mostrar los botones",
        welcome: "Tu Mac está a la escucha. Usa los botones de abajo o el menú de comandos.",
        stopped: "El control desde Telegram está desactivado. Puedes volver a activarlo en los ajustes de FishCharge en tu Mac.",
        missed: { "El Mac estaba en reposo o sin conexión, así que no se ejecutaron estas órdenes atrasadas: \($0). Envíalas de nuevo si aún las necesitas." },
        pressAgain: "Este botón ha caducado. Envía la orden de nuevo.",
        lowPowerIsOn: "El modo de bajo consumo está activado",
        lowPowerIsOff: "El modo de bajo consumo está desactivado",
        limitAsk: "Elige el límite:",
        limitSet: { "El límite de carga ahora es \($0)%" },
        fullOnce: "Una vez al 100%",
        fullActive: "Carga única al 100%",
        fullStarted: "Cargando una vez al 100%. El límite volverá después o al desconectar el cargador.",
        fullWaiting: "El cargador no está conectado. Si lo conectas en 24 horas, el Mac se cargará una vez al 100%.",
        locked: "El Mac está bloqueado",
        lockFailed: "macOS no bloqueó el Mac. Comprueba que el usuario tenga contraseña.",
        screenIsOff: "La pantalla está apagada. Con la tapa abierta, el Mac seguirá activo una hora más para recibir órdenes.",
        screenOffFailed: "La pantalla no se apagó",
        screenIsOn: "La pantalla está encendida. Si el Mac está bloqueado, hay que escribir la contraseña en él.",
        screenOnFailed: "La pantalla no se encendió",
        lidIsClosed: "La tapa está cerrada y la pantalla no puede encenderse",
        shutdownAsk: { "¿Apagar «\($0)»? No podrás encenderlo desde Telegram." },
        shutdownYes: "Apagar",
        shutdownSoon: { "El Mac se apagará en \($0) segundos" },
        shutdownCancelled: "El Mac sigue encendido",
        shutdownNow: "Apagando…",
        shutdownRuns: "El Mac ya se está apagando",
        shutdownSlept: "El Mac entró en reposo durante la cuenta atrás y no se apagó",
        shutdownDenied: "macOS no permitió que FishCharge apagara el Mac. Permítelo en el Mac: Ajustes del Sistema → Privacidad y seguridad → Automatización → FishCharge.",
        shutdownBlocked: { "El Mac sigue encendido. Estos programas no se cerraron: \($0). Alguno puede estar preguntando por un documento sin guardar." },
        shutdownFailed: "El Mac sigue encendido: macOS no lo apagó",
        forceAsk: "¿Apagar de todos modos? Se perderán los cambios sin guardar.",
        forceYes: "Apagar sin guardar",
        forceNo: "Dejar encendido",
        timeLeft: { "quedan unos \($0)" },
        timeLeftUnknown: "macOS aún calcula el tiempo restante",
        chargerOn: "Cargador conectado",
        chargerOff: "Cargador desconectado",
        onMains: { "con corriente: \($0)" },
        onBattery: { "con batería: \($0)" },
        screenLit: { "Pantalla encendida: \($0)" },
        screenDark: { "Pantalla apagada: \($0)" },
        isLocked: "Bloqueado",
        isUnlocked: "Sin bloquear",
        untouched: { "sin uso: \($0)" },
        atLeast: { "al menos \($0)" },
        underMinute: "menos de un minuto",
        usesNow: { "Consume ahora \($0) W" },
        energyToday: { "hoy \($0)" },
        adapter: { "Adaptador de \($0) W" },
        intoBattery: { "\($0) W a la batería" },
        battery: "Batería",
        capacity: { "\($0)% de la capacidad original" },
        cycles: { "ciclos: \($0)" },
        cpu: { "Procesador: \($0)%" },
        memory: { "Memoria: \($0) de \($1) GB en uso" },
        memoryIsTight: "empieza a faltar",
        disk: { "Disco: \($0) de \($1) GB libres" },
        heatNormal: "Sin sobrecalentamiento",
        heatFair: "Algo caliente",
        heatSerious: "Caliente, macOS reduce la velocidad",
        heatCritical: "Temperatura crítica",
        keepsAwake: { "Impiden el reposo: \($0)" },
        nothingKeepsAwake: "Ningún programa impide el reposo",
        openPrograms: { "Abiertos: \($0)" },
        heaviest: "Programas que más consumen",
        usage: { "procesador \($0)%, energía \($1)" },
        usageNote: "Aquí 100% es un núcleo totalmente ocupado. La energía es una estimación relativa de macOS, no vatios."
    )

    static let ja = RemoteStrings(
        control: "TelegramからこのMacを操作",
        controlHint: "状態の確認、低電力モード、充電の上限、ロック、画面、システム終了を操作できます。ボットはあなたのチャットだけに従うため、あなたのTelegramを開ける人なら誰でも使えます。",
        stayAwake: "充電器の接続中はスリープしない",
        stayAwakeHint: "Macのスリープ中、ボットは応答できません。ふたを閉じると、通常はこの設定でもスリープします。",
        botIsTaken: "別のMacまたはプログラムがこのボットのコマンドを受信しています。Macごとに別のボットを作成してください。",
        updateWaits: "Telegramからの操作がオンの間、アップデートは自動でインストールされません。Macでインストールしてください。その後macOSがボットのトークンへのアクセスを確認する場合があり、応答するまでボットは動きません。",
        status: "状態",
        lowPowerOn: "低電力モード オン",
        lowPowerOff: "低電力モード オフ",
        limit: "充電の上限",
        lock: "ロック",
        screenOff: "画面オフ",
        screenOn: "画面オン",
        shutdown: "Macをシステム終了",
        help: "ボタンを表示",
        welcome: "Macがコマンドを待っています。下のボタンかコマンドメニューを使ってください。",
        stopped: "Telegramからの操作はオフになりました。MacのFishChargeの設定で再びオンにできます。",
        missed: { "Macがスリープ中またはオフラインだったため、遅れて届いたコマンドは実行しませんでした: \($0)。必要ならもう一度送信してください。" },
        pressAgain: "このボタンは期限切れです。コマンドをもう一度送信してください。",
        lowPowerIsOn: "低電力モードはオンです",
        lowPowerIsOff: "低電力モードはオフです",
        limitAsk: "上限を選んでください:",
        limitSet: { "充電の上限を\($0)%にしました" },
        fullOnce: "1回だけ100%まで",
        fullActive: "1回だけ100%まで充電",
        fullStarted: "1回だけ100%まで充電します。完了するか充電器を外すと、上限が元に戻ります。",
        fullWaiting: "充電器が接続されていません。24時間以内に接続すると、1回だけ100%まで充電します。",
        locked: "Macをロックしました",
        lockFailed: "macOSがMacをロックしませんでした。ユーザにパスワードが設定されているか確認してください。",
        screenIsOff: "画面をオフにしました。ふたが開いていれば、あと1時間はスリープせずにコマンドを受け付けます。",
        screenOffFailed: "画面をオフにできませんでした",
        screenIsOn: "画面をオンにしました。Macがロックされている場合は、Macでパスワードを入力してください。",
        screenOnFailed: "画面をオンにできませんでした",
        lidIsClosed: "ふたが閉じているため、画面をオンにできません",
        shutdownAsk: { "「\($0)」をシステム終了しますか？Telegramから起動することはできません。" },
        shutdownYes: "システム終了",
        shutdownSoon: { "\($0)秒後にシステムを終了します" },
        shutdownCancelled: "Macは起動したままです",
        shutdownNow: "システムを終了しています…",
        shutdownRuns: "すでにシステムを終了しています",
        shutdownSlept: "カウントダウン中にMacがスリープしたため、システム終了を中止しました",
        shutdownDenied: "macOSがFishChargeによるシステム終了を許可しませんでした。Macの「システム設定」→「プライバシーとセキュリティ」→「オートメーション」→「FishCharge」で許可してください。",
        shutdownBlocked: { "Macはまだ起動しています。終了しなかったアプリ: \($0)。保存していない書類について確認中かもしれません。" },
        shutdownFailed: "Macはまだ起動しています。macOSがシステムを終了しませんでした",
        forceAsk: "それでも終了しますか？保存していない変更は失われます。",
        forceYes: "保存せずに終了",
        forceNo: "起動したままにする",
        timeLeft: { "残り約\($0)" },
        timeLeftUnknown: "残り時間を計算中",
        chargerOn: "充電器は接続中",
        chargerOff: "充電器は未接続",
        onMains: { "電源で動作: \($0)" },
        onBattery: { "バッテリーで動作: \($0)" },
        screenLit: { "画面オン: \($0)" },
        screenDark: { "画面オフ: \($0)" },
        isLocked: "ロック中",
        isUnlocked: "ロックなし",
        untouched: { "無操作: \($0)" },
        atLeast: { "\($0)以上" },
        underMinute: "1分未満",
        usesNow: { "現在の消費電力 \($0) W" },
        energyToday: { "今日 \($0)" },
        adapter: { "アダプタ \($0) W" },
        intoBattery: { "バッテリーへ \($0) W" },
        battery: "バッテリー",
        capacity: { "新品時の容量の\($0)%" },
        cycles: { "充放電回数: \($0)" },
        cpu: { "プロセッサ: \($0)%" },
        memory: { "メモリ: \($1) GB中\($0) GBを使用" },
        memoryIsTight: "不足しています",
        disk: { "ディスク: \($1) GB中\($0) GBが空き" },
        heatNormal: "過熱なし",
        heatFair: "少し熱くなっています",
        heatSerious: "高温のため、macOSが速度を下げています",
        heatCritical: "危険な高温です",
        keepsAwake: { "スリープを妨げているもの: \($0)" },
        nothingKeepsAwake: "スリープを妨げているアプリはありません",
        openPrograms: { "開いているアプリ: \($0)" },
        heaviest: "負荷の高いプログラム",
        usage: { "プロセッサ \($0)%、電力 \($1)" },
        usageNote: "ここでの100%は、1つのコアがすべて使われている状態です。電力はmacOSによる相対的な目安で、ワット数ではありません。"
    )

    static let ru = RemoteStrings(
        control: "Управлять этим Mac из Telegram",
        controlHint: "Состояние, энергосбережение, лимит, блокировка, экран и выключение. Бот слушается только вашего чата, поэтому командовать сможет любой, кто откроет ваш Telegram.",
        stayAwake: "Не засыпать, пока подключена зарядка",
        stayAwakeHint: "Пока Mac спит, бот не отвечает. С закрытой крышкой Mac обычно всё равно засыпает.",
        botIsTaken: "команды этого бота уже получает другой Mac или программа. Создайте для каждого Mac отдельного бота.",
        updateWaits: "Пока включено управление из Telegram, обновления сами не ставятся. Установите это на Mac: потом macOS может спросить доступ к токену бота, и до ответа бот будет молчать.",
        status: "Состояние",
        lowPowerOn: "Энергосбережение: вкл.",
        lowPowerOff: "Энергосбережение: выкл.",
        limit: "Лимит заряда",
        lock: "Заблокировать",
        screenOff: "Выключить экран",
        screenOn: "Включить экран",
        shutdown: "Выключить Mac",
        help: "Показать кнопки",
        welcome: "Mac ждёт команд. Нажимайте кнопки внизу или выбирайте команды в меню.",
        stopped: "Управление из Telegram выключено. Включить его снова можно в настройках FishCharge на Mac.",
        missed: { "Mac спал или был не в сети, поэтому запоздавшие команды не выполнены: \($0). Отправьте их снова, если они ещё нужны." },
        pressAgain: "Кнопка устарела. Отправьте команду ещё раз.",
        lowPowerIsOn: "Энергосбережение включено",
        lowPowerIsOff: "Энергосбережение выключено",
        limitAsk: "Выберите лимит:",
        limitSet: { "Теперь лимит зарядки \($0)%" },
        fullOnce: "Один раз до 100%",
        fullActive: "Разовая зарядка до 100%",
        fullStarted: "Один раз заряжаю до 100%. После этого или при отключении зарядки лимит вернётся.",
        fullWaiting: "Зарядка не подключена. Если подключить её в течение суток, Mac один раз зарядится до 100%.",
        locked: "Mac заблокирован",
        lockFailed: "macOS не заблокировала Mac. Проверьте, что у пользователя задан пароль.",
        screenIsOff: "Экран выключен. С открытой крышкой Mac ещё час не уснёт, чтобы принимать команды.",
        screenOffFailed: "Экран не выключился",
        screenIsOn: "Экран включён. Если Mac заблокирован, пароль нужно ввести на нём самом.",
        screenOnFailed: "Экран не включился",
        lidIsClosed: "Крышка закрыта, поэтому экран не включить",
        shutdownAsk: { "Выключить «\($0)»? Включить его из Telegram не получится." },
        shutdownYes: "Выключить",
        shutdownSoon: { "Выключу через \($0) секунд" },
        shutdownCancelled: "Mac остаётся включённым",
        shutdownNow: "Выключаю…",
        shutdownRuns: "Mac уже выключается",
        shutdownSlept: "Mac уснул во время отсчёта, поэтому выключение отменено",
        shutdownDenied: "macOS не разрешила FishCharge выключить Mac. Разрешите это на Mac: Системные настройки → Конфиденциальность и безопасность → Автоматизация → FishCharge.",
        shutdownBlocked: { "Mac всё ещё включён. Не закрылись программы: \($0). Возможно, какая-то из них спрашивает о несохранённом документе." },
        shutdownFailed: "Mac всё ещё включён: macOS его не выключила",
        forceAsk: "Выключить принудительно? Всё несохранённое пропадёт.",
        forceYes: "Выключить без сохранения",
        forceNo: "Оставить включённым",
        timeLeft: { "хватит примерно на \($0)" },
        timeLeftUnknown: "оставшееся время macOS ещё считает",
        chargerOn: "Зарядка подключена",
        chargerOff: "Зарядка отключена",
        onMains: { "работает от сети \($0)" },
        onBattery: { "работает от батареи \($0)" },
        screenLit: { "Экран горит \($0)" },
        screenDark: { "Экран не горит \($0)" },
        isLocked: "Mac заблокирован",
        isUnlocked: "Mac не заблокирован",
        untouched: { "его не трогали \($0)" },
        atLeast: { "не меньше \($0)" },
        underMinute: "меньше минуты",
        usesNow: { "Сейчас потребляет \($0) Вт" },
        energyToday: { "за сегодня \($0)" },
        adapter: { "Адаптер \($0) Вт" },
        intoBattery: { "в батарею идёт \($0) Вт" },
        battery: "Батарея",
        capacity: { "\($0)% ёмкости новой" },
        cycles: { "циклов: \($0)" },
        cpu: { "Процессор: \($0)%" },
        memory: { "Память: занято \($0) из \($1) ГБ" },
        memoryIsTight: "её не хватает",
        disk: { "Диск: свободно \($0) из \($1) ГБ" },
        heatNormal: "Перегрева нет",
        heatFair: "Немного нагрелся",
        heatSerious: "Сильно нагрелся, macOS снижает скорость",
        heatCritical: "Критический перегрев",
        keepsAwake: { "Не дают уснуть: \($0)" },
        nothingKeepsAwake: "Программы не мешают уснуть",
        openPrograms: { "Открыты: \($0)" },
        heaviest: "Сильнее всего нагружают Mac",
        usage: { "процессор \($0)%, энергия \($1)" },
        usageNote: "Здесь 100% — одно полностью занятое ядро. Энергия — относительная оценка macOS, а не ватты."
    )
}

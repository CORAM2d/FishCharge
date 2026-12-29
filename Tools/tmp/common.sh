set -uo pipefail
sed -i '' 's#https://api.telegram.org#http://127.0.0.1:8099#' Sources/App/Telegram.swift
sed -i '' "s/countdown: TimeInterval = 30 /countdown: TimeInterval = ${COUNTDOWN:-4} /" Sources/App/RemoteControl.swift
sed -i '' 's/static func loadToken() throws -> String {/static func loadToken() throws -> String { if server.contains("127") { return "123456:AAAAAAAAAAAAAAAAAAAAAAAAAAAA" }/' Sources/App/Telegram.swift
# На Mac от GitHub нет ни SMC, ни батареи: служба должна работать и без них.
sed -i '' 's/guard service != 0 else { return nil }/guard service != 0 else { return }/; s/guard IOServiceOpen(\(.*\)) == kIOReturnSuccess else { return nil }/_ = IOServiceOpen(\1)/' Sources/Helper/SMC.swift
sed -i '' 's/guard let battery = BatteryState.read() else { return }/guard let battery = BatteryState.read() else { publish(); return }/' Sources/Helper/main.swift
# Условная батарея: процент, питание от сети, идёт зарядка, кабель подключён.
echo "64 0 0 0" > /tmp/battery; chmod 666 /tmp/battery
sed -i '' 's/static func read() -> BatteryState? {/static func read() -> BatteryState? { if let t = try? String(contentsOfFile: "\/tmp\/battery", encoding: .utf8) { let n = t.split(whereSeparator: \\.isWhitespace).compactMap { Int($0) }; return BatteryState(percent: n[0], onAC: n[1] == 1, charging: n[2] == 1, pluggedIn: n[3] == 1) }/' Sources/Shared/Shared.swift
sed -i '' 's/static func batteryProperties() -> \[String: Any\] {/static func batteryProperties() -> [String: Any] { if FileManager.default.fileExists(atPath: "\/tmp\/battery") { return ["Temperature": 3042, "DesignCapacity": 6249, "BatteryData": ["CycleCount": 143, "NominalChargeCapacity": 5890], "Voltage": 12345, "Amperage": 2500, "ExternalConnected": true] }/' Sources/App/Energy.swift
sed -i '' 's/^FLAGS=(-O /FLAGS=(-Onone /' build.sh
/usr/libexec/PlistBuddy -c 'Add :NSAppTransportSecurity dict' -c 'Add :NSAppTransportSecurity:NSAllowsLocalNetworking bool true' Resources/Info.plist
FISHCHARGE_ARCH=$(uname -m) bash build.sh build 2>&1 | grep -E "error|warning" 
sw_vers | tail -2; uname -m
sudo bash build/FishCharge.app/Contents/Resources/service.sh install "$PWD/build/FishCharge.app" "$USER" 2>&1 | tail -5
touch bot.log; chmod 666 bot.log; sudo launchctl submit -l local.bot -o "$PWD/bot.log" -e "$PWD/bot.log" -- "$(which python3)" -I "$PWD/Tools/tmp/bot.py"
until nc -z 127.0.0.1 8099; do sleep 0.5; done
D="defaults write local.fishcharge.app"
$D telegramBot test_bot; $D telegramChat -int 777; $D telegramControl -bool true; $D autoUpdate -bool false; $D language ${LANGUAGE:-ru}
ctl() { curl -s -m 5 -X POST "http://127.0.0.1:8099/ctl/$1" -d "$2" > /dev/null; sleep "${3:-2}"; }
shot() { screencapture -x /tmp/s.png && sips -s format jpeg -s formatOptions 35 -Z 900 /tmp/s.png --out /tmp/s.jpg >/dev/null && { echo "SHOT $1"; base64 -b 180 -i /tmp/s.jpg; echo "ENDSHOT"; }; }
start() { open /Applications/FishCharge.app; sleep 5; pgrep -lx FishCharge || echo "НЕ ЗАПУЩЕНА"; }
finish() { echo "=== bot.log"; cat bot.log; ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i fish; }

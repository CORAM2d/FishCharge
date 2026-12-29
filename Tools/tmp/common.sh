set -uo pipefail
sed -i '' 's#https://api.telegram.org#http://127.0.0.1:8099#' Sources/App/Telegram.swift
sed -i '' "s/countdown: TimeInterval = 30 /countdown: TimeInterval = ${COUNTDOWN:-4} /" Sources/App/RemoteControl.swift
sed -i '' 's/static func loadToken() throws -> String {/static func loadToken() throws -> String { if server.contains("127") { return "123456:AAAAAAAAAAAAAAAAAAAAAAAAAAAA" }/' Sources/App/Telegram.swift
# На Mac от GitHub нет ни SMC, ни батареи: служба должна работать и без них.
sed -i '' 's/guard service != 0 else { return nil }/guard service != 0 else { return }/; s/guard IOServiceOpen(\(.*\)) == kIOReturnSuccess else { return nil }/_ = IOServiceOpen(\1)/' Sources/Helper/SMC.swift
sed -i '' 's/guard let battery = BatteryState.read() else { return }/guard let battery = BatteryState.read() else { publish(); return }/' Sources/Helper/main.swift
sed -i '' 's/^FLAGS=(-O /FLAGS=(-Onone /' build.sh
/usr/libexec/PlistBuddy -c 'Add :NSAppTransportSecurity dict' -c 'Add :NSAppTransportSecurity:NSAllowsLocalNetworking bool true' Resources/Info.plist
FISHCHARGE_ARCH=$(uname -m) bash build.sh build 2>&1 | grep -E "error|warning" 
sw_vers | tail -2; uname -m
sudo bash build/FishCharge.app/Contents/Resources/service.sh install "$PWD/build/FishCharge.app" "$USER" 2>&1 | tail -5
python3 -I Tools/tmp/bot.py > bot.log 2>&1 &
until nc -z 127.0.0.1 8099; do sleep 0.5; done
D="defaults write local.fishcharge.app"
$D telegramBot test_bot; $D telegramChat -int 777; $D telegramControl -bool true; $D autoUpdate -bool false; $D language ${LANGUAGE:-ru}
ctl() { curl -s -m 5 -X POST "http://127.0.0.1:8099/ctl/$1" -d "$2" > /dev/null; sleep "${3:-2}"; }
shot() { screencapture -x /tmp/s.png && sips -s format jpeg -s formatOptions 35 -Z 900 /tmp/s.png --out /tmp/s.jpg >/dev/null && { echo "SHOT $1"; base64 -b 180 -i /tmp/s.jpg; echo "ENDSHOT"; }; }
start() { open /Applications/FishCharge.app; sleep 5; pgrep -lx FishCharge || echo "НЕ ЗАПУЩЕНА"; }
finish() { echo "=== bot.log"; cat bot.log; ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i fish; }

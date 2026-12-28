# Значок выключен в «Системные настройки» → «Строка меню»: что видит программа и что показывает FishCharge.
A=$(uname -m); mkdir -p t/new t/Probe.app/Contents/MacOS; echo "$A $(sw_vers -productVersion)"
swiftc Tools/tmp/wins.swift -o t/wins & swiftc -swift-version 5 -target $A-apple-macos13.0 Tools/tmp/allowed.swift -o t/Probe.app/Contents/MacOS/Probe &
sed -i '' "s/arm64-apple/$A-apple/" build.sh; bash build.sh t/new & wait
plutil -create xml1 t/Probe.app/Contents/Info.plist
for kv in "CFBundleIdentifier local.fishcharge.probe" "CFBundleExecutable Probe" "CFBundleName Probe" "CFBundlePackageType APPL"; do plutil -insert ${kv% *} -string ${kv#* } t/Probe.app/Contents/Info.plist; done
plutil -insert LSUIElement -bool true t/Probe.app/Contents/Info.plist; codesign --force --sign - t/Probe.app
APP=/Applications/FishCharge.app; ID=local.fishcharge.app; PR=local.fishcharge.probe; SHOTS=()
shot() { screencapture -x t/$1.png; sips -s format jpeg -s formatOptions 55 -Z 1100 t/$1.png --out t/$1.jpg >/dev/null; SHOTS+=("$1"); }
probe() { rm -f /tmp/allowed.txt; echo "== probe: $1"; open t/Probe.app; sleep 7.5; cat /tmp/allowed.txt; }
restart() { killall cfprefsd ControlCenter 2>/dev/null; sleep 4; }
echo BEGIN
probe "first start"; python3 Tools/tmp/allow.py $PR show
python3 Tools/tmp/allow.py $PR false; restart; probe "switched off"; python3 Tools/tmp/allow.py $PR show | head -2; defaults read $PR 2>&1 | head -5
python3 Tools/tmp/allow.py $PR true; restart; probe "switched on again"; defaults read $PR 2>&1 | head -5
sudo bash t/new/FishCharge.app/Contents/Resources/service.sh install "$PWD/t/new/FishCharge.app" "$USER" && echo "service ok"
defaults write $ID language ru; open $APP; sleep 5; t/wins | grep -E "front|FishCharge|Item-0"; shot fish-on; pkill -x FishCharge; sleep 1
python3 Tools/tmp/allow.py $ID false; restart; open $APP; sleep 7; t/wins | grep -E "front|FishCharge|Item-0"; shot fish-off; defaults read $ID | grep -i status; pkill -x FishCharge; sleep 1
python3 Tools/tmp/allow.py $ID true; restart; open $APP; sleep 5; t/wins | grep -E "front|FishCharge|Item-0"; pkill -x FishCharge
echo "== settings pane"; open "x-apple.systempreferences:com.apple.ControlCenter-Settings.extension"; sleep 9; t/wins | grep -iE "front|settings"; shot pane
echo END
for n in "${SHOTS[@]}"; do base64 -i t/$n.jpg | tr -d '\n' | fold -w 4000 | sed "s/^/@@$n@@/"; echo; done

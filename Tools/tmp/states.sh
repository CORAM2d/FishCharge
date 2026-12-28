# Значок и окна установленной программы: вход в систему, повторный запуск, тесная строка меню, выключенный значок, обновление.
A=$(uname -m); mkdir -p t/new; echo "$A $(sw_vers -productVersion)"; O=(-swift-version 5 -parse-as-library -target $A-apple-macos13.0)
swiftc Tools/tmp/wins.swift -o t/wins & swiftc "${O[@]}" Tools/tmp/probe.swift -o t/probe & swiftc "${O[@]}" Tools/tmp/crowd.swift -o t/crowd & swiftc -swift-version 5 Tools/tmp/openlogin.swift -o t/openlogin &
sed -i '' "s/arm64-apple/$A-apple/" build.sh; bash build.sh t/new & wait
APP=/Applications/FishCharge.app; ID=local.fishcharge.app; SHOTS=()
shot() { screencapture -x t/$1.png; sips -s format jpeg -s formatOptions 55 -Z 1100 t/$1.png --out t/$1.jpg >/dev/null; SHOTS+=("$1"); }
state() { echo "== $1"; t/wins | grep -E "front|FishCharge|Item-0"; shot "$1"; }
quit() { pkill -x FishCharge; sleep 1; }
echo BEGIN
sudo bash t/new/FishCharge.app/Contents/Resources/service.sh install "$PWD/t/new/FishCharge.app" "$USER" && echo "service ok"
defaults write $ID language ru; defaults write $ID autoUpdate -bool false
t/openlogin $APP; sleep 5; state login; open $APP; sleep 2; state again; quit
echo "-- no room"; t/probe alone; t/crowd 40 90 22 & sleep 3; t/probe crowded; open $APP; sleep 8; state no-room; quit; pkill crowd; sleep 1
echo "-- switched off"; python3 Tools/tmp/allow.py $ID false; killall cfprefsd ControlCenter; sleep 5; python3 Tools/tmp/allow.py $ID show | head -2; open $APP; sleep 9; state switched-off; quit
echo "== update right after the start"
sudo plutil -replace CFBundleShortVersionString -string 1.18.2 $APP/Contents/Info.plist && sudo codesign --force --sign - $APP 2>/dev/null
defaults delete $ID autoUpdate; defaults write $ID lastVersion 1.18.2; defaults write $ID lastUpdateCheck -date "$(date -u '+%Y-%m-%d %H:%M:%S +0000')"
t/openlogin $APP; T=$SECONDS; ver() { plutil -extract CFBundleShortVersionString raw $APP/Contents/Info.plist; }
while [[ $(ver) == 1.18.2 && $((SECONDS-T)) -lt 80 ]]; do sleep 2; done; echo "   version after $((SECONDS-T)) s: $(ver)"
echo END
for n in "${SHOTS[@]}"; do base64 -i t/$n.jpg | tr -d '\n' | fold -w 4000 | sed "s/^/@@$n@@/"; echo; done

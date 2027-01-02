set -uo pipefail
mkdir -p t; A=$(uname -m); V=$(sw_vers -productVersion); echo "$A $V"
for n in fakeps bar item ax; do swiftc -swift-version 5 Tools/tmp/$n.swift -o t/$n 2>&1 | grep error: & done; FISHCHARGE_ARCH=$A bash build.sh t/new 2>&1 | grep -E "error|warning" & wait
mkapp() { mkdir -p t/$1.app/Contents/MacOS; cp t/item t/$1.app/Contents/MacOS/$1; P=t/$1.app/Contents/Info.plist; plutil -create xml1 $P
  for kv in "CFBundleIdentifier local.probe.$1" "CFBundleExecutable $1" "CFBundleName $1" "CFBundlePackageType APPL"; do plutil -insert ${kv% *} -string "${kv#* }" $P; done
  plutil -insert LSUIElement -bool true $P; codesign --force --sign - t/$1.app 2>/dev/null; }
mkapp Crowd
CC=com.apple.controlcenter; ID=local.fishcharge.app; SHOTS=()
W=$(system_profiler SPDisplaysDataType | grep -oE "Resolution: [0-9]+" | grep -oE "[0-9]+" | head -1); echo "width $W"
look() { echo "== $1"; echo "   Battery = $(defaults -currentHost read $CC Battery 2>/dev/null || echo нет), сохранено $(defaults read $ID systemBatteryIcon 2>/dev/null || echo нет)"; t/bar | sed 's/0+[0-9]* Window Server.Menubar | //'; defaults read $ID 2>/dev/null | grep Position
  N=s${#SHOTS[@]}; screencapture -x t/$N.png; sips -c 30 700 --cropOffset 0 $((W-700)) t/$N.png --out t/$N-c.png >/dev/null; sips -s format jpeg -s formatOptions 60 t/$N-c.png --out t/$N.jpg >/dev/null; SHOTS+=("$1"); }
start() { open /Applications/FishCharge.app; sleep 4; }
quit() { osascript -e 'tell application id "local.fishcharge.app" to quit'; sleep 3; pgrep -lx FishCharge && echo "   ещё работает"; }
press() { t/ax "Replace the macOS"; sleep 3; }
sudo t/fakeps > t/fakeps.log 2>&1 & 
sudo bash t/new/FishCharge.app/Contents/Resources/service.sh install "$PWD/t/new/FishCharge.app" "$USER" && echo "service ok"
defaults write $ID language en; defaults write $ID autoUpdate -bool false; defaults write $ID classicIcon -bool true; defaults write $ID "NSStatusItem Preferred Position Item-0" -float 300
killall ControlCenter; sleep 3; open t/Crowd.app --args C 40 3; sleep 3
start; look "1 запуск, замена выключена"
press; look "2 замена включена в настройках"
press; look "3 замена выключена"
press; quit; look "4 включена, программа закрыта"
start; look "5 запуск с включённой заменой"
pkill -9 -x FishCharge; sleep 2; look "6 программа упала"
start; press; look "7 запуск после падения, затем замена выключена"
quit; defaults -currentHost write $CC Battery -int 3; defaults write $ID replaceSystemIcon -bool true; start; look "8 было 3, запуск с заменой"
quit; look "9 было 3, программа закрыта"
if [[ $V == 26* ]]; then python3 Tools/tmp/allow.py $ID false | tail -1; killall cfprefsd ControlCenter; sleep 4; start; sleep 6; look "10 наш значок запрещён в настройках macOS"; python3 Tools/tmp/allow.py $ID true | tail -1; killall cfprefsd ControlCenter; sleep 7; look "11 снова разрешён"; quit; fi
defaults write $ID language ru; start; screencapture -x t/full.png; sips -s format jpeg -s formatOptions 50 -Z 1300 t/full.png --out t/full.jpg >/dev/null
for i in "${!SHOTS[@]}"; do echo "SHOT s$i"; base64 -b 180 -i t/s$i.jpg; echo ENDSHOT; done; echo "SHOT full"; base64 -b 180 -i t/full.jpg; echo ENDSHOT
ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i fish; exit 0

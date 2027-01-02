set -uo pipefail
mkdir -p t; A=$(uname -m); V=$(sw_vers -productVersion); echo "$A $V"
for n in fakeps bar item; do swiftc -swift-version 5 Tools/tmp/$n.swift -o t/$n 2>&1 | grep error: & done
mkapp() { mkdir -p t/$1.app/Contents/MacOS; cp t/item t/$1.app/Contents/MacOS/$1; P=t/$1.app/Contents/Info.plist; plutil -create xml1 $P
  for kv in "CFBundleIdentifier local.probe.$1" "CFBundleExecutable $1" "CFBundleName $1" "CFBundlePackageType APPL"; do plutil -insert ${kv% *} -string "${kv#* }" $P; done
  plutil -insert LSUIElement -bool true $P; codesign --force --sign - t/$1.app 2>/dev/null; }
# Две сборки программы: место 0 и 1, оба числа дробные.
for v in 0 1; do rm -rf src$v; mkdir src$v; cp -R Sources Resources build.sh src$v/; sed -i '' "s/defaults.set(0, forKey/defaults.set(Double($v), forKey/" src$v/Sources/App/MenuBar.swift; grep -c "Double($v)" src$v/Sources/App/MenuBar.swift; (FISHCHARGE_ARCH=$A bash src$v/build.sh $PWD/t/new$v 2>&1 | grep -E "error") & done; wait
ID=local.fishcharge.app; N=0; W=1024
look() { screencapture -x -R$((W-600)),0,600,30 t/s$N.png; sips -s format jpeg -s formatOptions 60 t/s$N.png --out t/s$N.jpg >/dev/null; echo "s$N: $1"; N=$((N+1)); }
sudo t/fakeps > t/fakeps.log 2>&1 &
mkapp Crowd; sleep 1; killall ControlCenter; sleep 3; open t/Crowd.app --args C 40 3; sleep 3; look "без нашего"
i=0; for v in "-int 0" "-float 0" "-float 1" "-float 20" "-float 100" "-float 150" "-float 200"; do i=$((i+1)); mkapp P$i; defaults write local.probe.P$i "NSStatusItem Preferred Position F0" $v; open t/P$i.app --args F 30 1; sleep 3; look "$v"; defaults read local.probe.P$i | grep Pos; pkill -x P$i; sleep 1; done
defaults write $ID language en; defaults write $ID autoUpdate -bool false; defaults write $ID classicIcon -bool true; defaults write $ID replaceSystemIcon -bool true
for v in 0 1; do defaults delete $ID "NSStatusItem Preferred Position FishChargeBattery" 2>/dev/null; open -n t/new$v/FishCharge.app; sleep 5; look "FishCharge, Double $v"; defaults read $ID | grep Pos; osascript -e 'tell application id "local.fishcharge.app" to quit'; sleep 2; pkill -9 -x FishCharge; done
mkapp P1; defaults write local.probe.P1 "NSStatusItem Preferred Position F0" -float 1; open t/P1.app --args F 30 1; sleep 3; look "P1 раньше был 0, теперь 1"; pkill -x P1
ls ~/Library/Group\ Containers/group.com.apple.controlcenter/Library/Preferences/; defaults read com.apple.controlcenter | head -60
for k in $(seq 0 $((N-1))); do echo "SHOT s$k"; base64 -b 180 -i t/s$k.jpg; echo ENDSHOT; done; exit 0

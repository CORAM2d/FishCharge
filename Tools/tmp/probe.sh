set -uo pipefail
mkdir -p t; for n in fakeps bar item; do swiftc -swift-version 5 Tools/tmp/$n.swift -o t/$n 2>&1 | grep error: & done; wait
mkapp() { mkdir -p t/$1.app/Contents/MacOS; cp t/item t/$1.app/Contents/MacOS/$1; P=t/$1.app/Contents/Info.plist; plutil -create xml1 $P
  for kv in "CFBundleIdentifier local.probe.$1" "CFBundleExecutable $1" "CFBundleName $1" "CFBundlePackageType APPL"; do plutil -insert ${kv% *} -string "${kv#* }" $P; done
  plutil -insert LSUIElement -bool true $P; codesign --force --sign - t/$1.app 2>/dev/null; }
mkapp Crowd; mkapp Ours
CC=com.apple.controlcenter
dump() { echo "-- byHost:"; defaults -currentHost read $CC 2>&1 | tr -s ' \n' ' ' | cut -c1-1500; echo; echo "-- user:"; defaults read $CC 2>&1 | grep -iE "NSStatusItem" ; }
step() { echo; echo "=== $1"; }
echo "$(uname -m) $(sw_vers -productVersion)"
step "как есть"; dump; t/bar; ls ~/Library/Group\ Containers/ | grep -i control
step "условная батарея"; sudo t/fakeps > t/fakeps.log 2>&1 & sleep 5; cat t/fakeps.log; pmset -g batt; t/bar
step "перезапуск Пункта управления"; killall ControlCenter; sleep 5; t/bar; dump | grep -iE "batt|byHost"
for v in 9 3 12 6; do step "Battery=$v, без перезапуска"; defaults -currentHost write $CC Battery -int $v; sleep 4; t/bar; killall ControlCenter; sleep 5; echo "   после перезапуска"; t/bar; defaults read $CC | grep -i batt; done
for m in Sound Bluetooth; do for v in 18 24; do step "$m=$v"; defaults -currentHost write $CC $m -int $v; sleep 4; t/bar; killall ControlCenter; sleep 5; echo "   после перезапуска"; t/bar; defaults read $CC | grep -i $m; done; done
defaults -currentHost write $CC Sound -int 18; defaults -currentHost write $CC Bluetooth -int 18; defaults -currentHost write $CC Battery -int 3; killall ControlCenter; sleep 5
step "чужие значки"; open t/Crowd.app --args C 40 3; sleep 4; t/bar
ours() { step "наш: $1"; pkill -x Ours; sleep 1; if [ "$1" = none ]; then defaults delete local.probe.Ours 2>/dev/null; else defaults write local.probe.Ours "NSStatusItem Preferred Position F0" -float $1; fi
  open -n t/Ours.app --args F 30 1; sleep 5; t/bar; defaults read local.probe.Ours | grep -i Position; }
ours none; ours 0; ours 1; ours 100; ours 180; ours 0
step "потом появился ещё один чужой"; cp -R t/Crowd.app t/Late.app; plutil -replace CFBundleIdentifier -string local.probe.Late t/Late.app/Contents/Info.plist; codesign --force --sign - t/Late.app; open -n t/Late.app --args L 40 1; sleep 4; t/bar
step "перезапуск нашего"; pkill -x Ours; sleep 1; open -n t/Ours.app --args F 30 1; sleep 5; t/bar
step "перезапуск Пункта управления"; killall ControlCenter; sleep 6; t/bar; defaults read $CC | grep -iE Position
screencapture -x -R0,0,1100,40 t/s.png && sips -g pixelWidth -g pixelHeight t/s.png | tail -2; sips -s format jpeg -s formatOptions 70 t/s.png --out t/s.jpg > /dev/null; echo SHOT; base64 -b 180 -i t/s.jpg; echo ENDSHOT

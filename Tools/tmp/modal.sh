# Чем занят главный поток, пока вопроса нет на экране, и через сколько секунд он появляется.
A=$(uname -m); mkdir -p t; echo "$A $(sw_vers -productVersion)"
swiftc Tools/tmp/wins.swift -o t/wins & swiftc -swift-version 5 -target $A-apple-macos13.0 Tools/tmp/modal.swift -o t/modal &
sed -i '' "s/arm64-apple/$A-apple/" build.sh; bash build.sh t/new & wait
bundle() { local B=t/$1.app/Contents; mkdir -p $B/MacOS $B/Resources; cp t/modal $B/MacOS/M$1; [[ -n $2 ]] && cp Resources/AppIcon.icns $B/Resources/
  printf '<?xml version="1.0" encoding="UTF-8"?><plist version="1.0"><dict><key>CFBundleIdentifier</key><string>local.modal.%s</string><key>CFBundleName</key><string>M%s</string><key>CFBundleExecutable</key><string>M%s</string><key>CFBundleIconFile</key><string>AppIcon</string><key>CFBundlePackageType</key><string>APPL</string><key>LSUIElement</key><true/></dict></plist>' $1 $1 $1 > $B/Info.plist
  codesign --force --sign - t/$1.app 2>/dev/null; }
appear() { local p=$1 t0=$SECONDS i; for i in $(seq 1 45); do t/wins | grep -qE "on .*layer 8 $p" && { echo "   window of $p after $((SECONDS-t0)) s"; return; }; sleep 1; done; echo "   no window of $p in $((SECONDS-t0)) s"; }
stack() { sample $1 1 -mayDie -file t/s.txt >/dev/null 2>&1; awk '/main-thread/{p=1} p&&/Thread_/&&!/main-thread/{exit} p' t/s.txt | sed -E 's/^[ +!:|]*[0-9]+ //; s/ +\[0x[0-9a-f]+\]//' | tail -n +${2:-14} | head -70 | cut -c1-150; }
echo BEGIN
for h in queue loop; do bundle $h x; echo "== $h"; open --stderr t/$h.log t/$h.app --args $h; sleep 2; [[ $h == loop ]] && stack M$h; appear M$h; cat t/$h.log; pkill -x M$h; sleep 1; done
echo "== second start of the same app"; open --stderr t/loop.log t/loop.app --args loop; appear Mloop; pkill -x Mloop; sleep 1
echo "== FishCharge new"; open t/new/FishCharge.app; sleep 2; stack FishCharge; appear FishCharge; screencapture -x t/n.png; sips -s format jpeg -s formatOptions 50 -Z 900 t/n.png --out t/n.jpg >/dev/null; pkill -x FishCharge
echo END
base64 -i t/n.jpg | tr -d '\n' | fold -w 4000 | sed "s/^/@@n@@/"; echo

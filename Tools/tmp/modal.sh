# Каждый способ в отдельной программе; снимаем список окон через 4 и 12 секунд и стек главного потока.
A=$(uname -m); mkdir -p t; echo "$A $(sw_vers -productVersion)"
swiftc Tools/tmp/wins.swift -o t/wins & swiftc -swift-version 5 -target $A-apple-macos13.0 Tools/tmp/modal.swift -o t/modal & wait
lim() { local s=$1; shift; perl -e 'alarm shift; exec @ARGV' "$s" "$@"; }
HOW=(queue loop direct timer1 timer3 noitem noicon regular window modalwindow)
for h in "${HOW[@]}"; do
  B=t/$h.app/Contents; mkdir -p $B/MacOS; cp t/modal $B/MacOS/M$h
  printf '<?xml version="1.0" encoding="UTF-8"?><plist version="1.0"><dict><key>CFBundleIdentifier</key><string>local.modal.%s</string><key>CFBundleName</key><string>M%s</string><key>CFBundleExecutable</key><string>M%s</string><key>CFBundlePackageType</key><string>APPL</string><key>LSUIElement</key><true/></dict></plist>' $h $h $h > $B/Info.plist
  codesign --force --sign - t/$h.app 2>/dev/null
done
echo BEGIN
list() { t/wins | grep -E "front|M$1|Item-0" | tr '\n' ';'; echo; }
for h in "${HOW[@]}"; do
  open --stderr t/$h.log t/$h.app --args $h; sleep 5; echo "== $h"; list $h
  if [[ $h == queue || $h == loop || $h == modalwindow ]]; then lim 10 sample M$h 1 -mayDie -file t/$h.txt >/dev/null 2>&1; sed -n '/Call graph/,/Thread_.*[^)]$/p' t/$h.txt | head -60 | cut -c1-170; sleep 7; echo "-- 12 s later"; list $h; screencapture -x t/$h.png; sips -s format jpeg -s formatOptions 50 -Z 900 t/$h.png --out t/$h.jpg >/dev/null; fi
  cat t/$h.log; pkill -x M$h; sleep 1
done
echo END
for n in queue loop modalwindow; do base64 -i t/$n.jpg | tr -d '\n' | fold -w 4000 | sed "s/^/@@m-$n@@/"; echo; done

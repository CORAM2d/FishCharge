# Установка, тексты настроек в новых режимах, команда release при удалении.
mkdir -p t; swiftc Tools/tmp/wins.swift -o t/wins & bash build.sh build 2>&1 | grep -E "warning|error"; wait
APP=/Applications/FishCharge.app; ID=local.fishcharge.app; D="/Library/Application Support/FishCharge"; SHOTS=()
shot() { screencapture -x t/$1.png; sips -s format jpeg -s formatOptions 50 -Z 1000 t/$1.png --out t/$1.jpg >/dev/null; SHOTS+=("$1"); }
echo BEGIN; sudo bash build/FishCharge.app/Contents/Resources/service.sh install "$PWD/build/FishCharge.app" "$USER"; echo "install $?"
sleep 3; sudo cat /var/log/fishcharge.log | tail -2; sudo launchctl bootout system/local.fishcharge.helper
time sudo /Library/PrivilegedHelperTools/local.fishcharge.helper release; echo "release $?"
status() { echo "{\"mode\":\"$1\",\"holding\":$2,\"updated\":$(date +%s),\"nativeLimit\":true}" | sudo tee "$D/status.json" >/dev/null; }
defaults write $ID language ru
status native true; open $APP; sleep 5; status native true; sleep 6; t/wins | grep FishCharge; shot native
echo '{"enabled":true,"limit":70,"resumeGap":5}' > "$D/config.json"; pkill -x FishCharge; sleep 1; status adapter true; open $APP; sleep 5; status adapter true; sleep 6; shot adapter
pkill -x FishCharge; sudo bash build/FishCharge.app/Contents/Resources/service.sh uninstall; echo "uninstall $?"; ls -d $APP "$D" /Library/PrivilegedHelperTools/local.fishcharge.helper 2>&1 | head
ls ~/Library/Logs/DiagnosticReports /Library/Logs/DiagnosticReports 2>/dev/null | grep -i fish; echo END
for n in "${SHOTS[@]}"; do base64 -i t/$n.jpg | tr -d '\n' | fold -w 4000 | sed "s/^/@@$n@@/"; echo; done

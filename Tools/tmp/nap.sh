# Не усыпляет ли macOS (App Nap) программу без окон, когда значок виден и когда он выключен.
A=$(uname -m); mkdir -p t/new; echo "$A $(sw_vers -productVersion)"
swiftc -swift-version 5 Tools/tmp/openlogin.swift -o t/openlogin & sed -i '' "s/arm64-apple/$A-apple/" build.sh; bash build.sh t/new & wait
APP=/Applications/FishCharge.app; ID=local.fishcharge.app
ver() { plutil -extract CFBundleShortVersionString raw $APP/Contents/Info.plist; }
left() { curl -sS -o /dev/null -D - https://api.github.com/repos/CORAM2d/FishCharge/releases/latest | tr -d '\r' | grep -iE "^HTTP|^x-ratelimit-remaining" | paste -sd' ' -; }
old() { pkill -x FishCharge; sleep 1; rm -rf $APP; ditto t/new/FishCharge.app $APP; xattr -cr $APP; plutil -replace CFBundleShortVersionString -string 1.18.2 $APP/Contents/Info.plist; codesign --force --sign - $APP 2>/dev/null; defaults write $ID lastVersion 1.18.2; }
policy() { sudo taskinfo $1 2>/dev/null | grep -iE "nap|throttle|latency|suppress|darwin|role|apptype" | tr -s ' \t' ' ' | paste -sd'|' - | cut -c1-600; }
round() {
  echo "== $1"; old; echo "   GitHub: $(left)"; local start=$(date '+%Y-%m-%d %H:%M:%S'); T=$SECONDS
  if [[ $2 == login ]]; then t/openlogin $APP; else open $APP; fi; sleep 3; local P=$(pgrep -x FishCharge); policy $P
  while [[ $(ver) == 1.18.2 && $((SECONDS-T)) -lt ${3:-110} ]]; do sleep 1; [[ $((SECONDS-T)) == 25 ]] && policy $P; done
  echo "   version after $((SECONDS-T)) s: $(ver)   GitHub: $(left)"; policy $P
  echo "   started $start"; log show --start "$start" --info --predicate 'process == "FishCharge" AND subsystem == "com.apple.CFNetwork"' 2>/dev/null | grep -E "received response, status|finished with error|resuming" | awk '{print "   ", $2, $0}' | grep -oE "[0-9:.]+ .*(received response, status [0-9]+|finished with error.*|resuming.*)" | sed -E 's/^([0-9:.]+).*(received response, status [0-9]+|finished with error.{0,60}|resuming.{0,40}).*/   \1 \2/' | head -8
}
off() { python3 Tools/tmp/allow.py $ID $1 >/dev/null; killall cfprefsd ControlCenter; sleep 5; }
echo BEGIN
sudo bash t/new/FishCharge.app/Contents/Resources/service.sh install "$PWD/t/new/FishCharge.app" "$USER" && echo "service ok"
round "icon visible" login; open $APP; sleep 5; pkill -x FishCharge
off false
round "icon switched off, 1" login; round "icon switched off, 2" login
echo END

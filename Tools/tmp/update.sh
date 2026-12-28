# Обновление сразу после запуска: при входе в систему и при ручном запуске с открытым окном настроек.
A=$(uname -m); mkdir -p t/new; echo "$A $(sw_vers -productVersion)"
swiftc Tools/tmp/wins.swift -o t/wins & swiftc -swift-version 5 Tools/tmp/openlogin.swift -o t/openlogin &
sed -i '' "s/arm64-apple/$A-apple/" build.sh; bash build.sh t/new & wait
APP=/Applications/FishCharge.app; ID=local.fishcharge.app
lim() { local s=$1; shift; perl -e 'alarm shift; exec @ARGV' "$s" "$@"; }
api() { curl -sS -o /dev/null -D - https://api.github.com/repos/CORAM2d/FishCharge/releases/latest | tr -d '\r' | grep -iE "^HTTP|x-ratelimit-(remaining|reset)" | paste -sd' ' -; }
ver() { plutil -extract CFBundleShortVersionString raw $APP/Contents/Info.plist; }
old() { pkill -x FishCharge; sleep 1; rm -rf $APP; ditto t/new/FishCharge.app $APP; xattr -cr $APP; plutil -replace CFBundleShortVersionString -string 1.18.2 $APP/Contents/Info.plist; codesign --force --sign - $APP 2>/dev/null
  defaults write $ID lastVersion 1.18.2; defaults write $ID lastUpdateCheck -date "$(date -u '+%Y-%m-%d %H:%M:%S +0000')"; }
wait_new() { T=$SECONDS; while [[ $(ver) == 1.18.2 && $((SECONDS-T)) -lt $1 ]]; do sleep 1; done; echo "   version after $((SECONDS-T)) s: $(ver)"; }
net() { log show --last 3m --info --predicate 'process == "FishCharge" AND subsystem == "com.apple.CFNetwork"' 2>/dev/null | grep -oE "(received response, status [0-9]+|finished with error.*|summary for task .*(status_code|response_status)=[0-9]+)" | cut -c1-160 | sort | uniq -c | head -8; }
echo BEGIN
sudo bash t/new/FishCharge.app/Contents/Resources/service.sh install "$PWD/t/new/FishCharge.app" "$USER" && echo "service ok"; defaults write $ID language en
for i in 1 2; do echo "== login start $i"; old; echo "   $(api)"; t/openlogin $APP; wait_new 75; net; echo "   $(api)"; [[ $(ver) == 1.18.2 ]] && { t/wins | grep -E "front|FishCharge"; open $APP; sleep 4; lim 25 osascript -e 'tell application "System Events" to tell process "FishCharge" to get value of static texts of entire contents of window 1' 2>&1 | tr ',' '\n' | grep -iE "github|update|version|http|error|install" | head; }; done
echo "== started by hand"; old; echo "   $(api)"; open $APP; sleep 3; t/wins | grep -E "front|on .*FishCharge"; wait_new 50
lim 8 osascript -e 'tell application "System Events" to keystroke "w" using command down' || echo "keys are not allowed"; echo "   window closed"; wait_new 25; net
pkill -x FishCharge
echo END

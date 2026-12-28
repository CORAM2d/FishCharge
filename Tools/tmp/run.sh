# Первый запуск 1.18.3 и новой версии на чистом Mac, повторный запуск, вход в систему, тесная строка меню, обновление.
A=$(uname -m); mkdir -p t/old t/new; echo "$A $(sw_vers -productVersion)"
O=(-swift-version 5 -parse-as-library -target $A-apple-macos13.0)
swiftc Tools/tmp/wins.swift -o t/wins & swiftc "${O[@]}" Tools/tmp/probe.swift -o t/probe & swiftc "${O[@]}" Tools/tmp/crowd.swift -o t/crowd & swiftc "${O[@]}" Tools/tmp/cover.swift -o t/cover &
swiftc -swift-version 5 Tools/tmp/openlogin.swift -o t/openlogin &
sed -i '' "s/arm64-apple/$A-apple/" build.sh
bash build.sh t/new &
if [[ $A == arm64 ]]; then ( cd t/old && curl -sSfL -o a.zip https://github.com/CORAM2d/FishCharge/releases/download/v1.18.3/FishCharge-1.18.3.zip && ditto -x -k a.zip . ) &
else ( git fetch -q --depth 1 origin tag v1.18.3 && git worktree add -q /tmp/src v1.18.3 && cd /tmp/src && sed -i '' "s/arm64-apple/$A-apple/" build.sh && bash build.sh "$GITHUB_WORKSPACE/t/old" ) & fi
wait
lim() { local s=$1; shift; perl -e 'alarm shift; exec @ARGV' "$s" "$@"; }
shot() { screencapture -x t/$1.png; sips -s format jpeg -s formatOptions 55 -Z 1100 t/$1.png --out t/$1.jpg >/dev/null; SHOTS+=("$1"); }
mine() { t/wins | grep -E "front|FishCharge|Item-0|SecurityAgent"; }
state() { echo "== $1"; ps -axo pid=,stat=,comm= | grep "[F]ishCharge" | cut -c1-160; mine; [[ -n $2 ]] || shot "$1"; }
appear() { local t0=$(perl -MTime::HiRes=time -e 'print time') i; for i in $(seq 1 60); do t/wins | grep -qE "on .*layer [0-9] FishCharge" && { perl -MTime::HiRes=time -e 'printf "   window after %.1f s\n", time-shift' $t0; return; }; sleep 0.3; done; echo "   no window in $(perl -MTime::HiRes=time -e 'printf "%.0f", time-shift' $t0) s"; }
quit() { pkill -x FishCharge; sleep 1; }
SHOTS=()
echo BEGIN
defaults delete local.fishcharge.app 2>/dev/null
echo "== old, first start"; open t/old/FishCharge.app; appear; state old-1 ; quit
echo "== new, first start"; open t/new/FishCharge.app; appear; state new-1; quit
t/cover & C=$!; sleep 2
echo "== new, first start under another app"; open t/new/FishCharge.app; appear; state new-2
open t/new/FishCharge.app; sleep 1; state new-3-again x
echo "-- Return"; lim 8 osascript -e 'tell application "System Events" to key code 36' || echo "keys are not allowed"; sleep 4; state new-3-return
pkill SecurityAgent; quit
echo "== installed"
APP=/Applications/FishCharge.app; ID=local.fishcharge.app
sudo bash t/new/FishCharge.app/Contents/Resources/service.sh install "$PWD/t/new/FishCharge.app" "$USER" && echo "service ok"
open $APP; appear; state new-4-installed
echo "-- cmd W"; lim 8 osascript -e 'tell application "System Events" to keystroke "w" using command down' || echo "keys are not allowed"; sleep 1; state new-4-closed x; quit
t/openlogin $APP; sleep 3; state new-5-login; open $APP; sleep 2; state new-6-again x; quit; kill $C
echo "== no room in the menu bar"; t/probe alone; t/crowd 40 90 22 & sleep 3; t/probe crowded; open $APP; appear; sleep 6; state new-7-crowded; quit; wait
echo "== update right after the start"
sudo plutil -replace CFBundleShortVersionString -string 1.18.2 $APP/Contents/Info.plist && sudo codesign --force --sign - $APP 2>/dev/null
defaults write $ID lastVersion 1.18.2; defaults write $ID lastUpdateCheck -date "$(date -u '+%Y-%m-%d %H:%M:%S +0000')"
t/openlogin $APP; T=$SECONDS
ver() { plutil -extract CFBundleShortVersionString raw $APP/Contents/Info.plist; }
while [[ $(ver) == 1.18.2 && $((SECONDS-T)) -lt 80 ]]; do sleep 2; done; echo "   version after $((SECONDS-T)) s: $(ver)"
echo "== command for Alex"; open t/old/FishCharge.app; sleep 3
zsh -c '{ sw_vers -productVersion; ps -axo pid,stat,etime,comm | grep "[F]ishCharge"; ls -d /Applications/FishCharge.app /Library/PrivilegedHelperTools/local.fishcharge.helper; sample FishCharge 1 -file /tmp/fish.txt; sed -n "/main-thread/,/^$/p" /tmp/fish.txt | head -70; } 2>&1 | pbcopy'; pbpaste | cut -c1-120 | head -24; pbpaste | wc
echo END
for n in "${SHOTS[@]}"; do base64 -i t/$n.jpg | tr -d '\n' | fold -w 4000 | sed "s/^/@@$n@@/"; echo; done

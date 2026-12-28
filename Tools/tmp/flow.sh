# Весь путь первой установки: скачанная копия, кнопка «Установить», окно с паролем, настройки установленной программы.
A=$(uname -m); mkdir -p t/old t/new; echo "$A $(sw_vers -productVersion)"
swiftc Tools/tmp/wins.swift -o t/wins & sed -i '' "s/arm64-apple/$A-apple/" build.sh; bash build.sh t/new &
wait
APP=/Applications/FishCharge.app; ID=local.fishcharge.app; RIGHT=system.privilege.admin; SHOTS=()
now() { perl -MTime::HiRes=time -e 'print time'; }
lim() { local s=$1; shift; perl -e 'alarm shift; exec @ARGV' "$s" "$@"; }
shot() { screencapture -x t/$1.png; sips -s format jpeg -s formatOptions 55 -Z 1100 t/$1.png --out t/$1.jpg >/dev/null; SHOTS+=("$1"); }
# until <что ждём> <секунд> <образец строки окна>
until_win() { local t0=$(now) i; for ((i=0; i<$2*3; i++)); do t/wins | grep -qE "$3" && { perl -MTime::HiRes=time -e 'printf "   %s after %.1f s\n", $ARGV[1], time-$ARGV[0]' $t0 "$1"; return 0; }; sleep 0.3; done; echo "   no $1 in $2 s"; return 1; }
state() { echo "== $1"; ps -axo pid=,stat=,comm= | grep "[F]ishCharge" | cut -c1-170; t/wins | grep -iE "front|FishCharge|Item-0|Security|auth"; shot "$1"; }
key() { lim 8 osascript -e "tell application \"System Events\" to key code $1" || echo "   keys are not allowed"; }
quit() { pkill SecurityAgent; pkill -x FishCharge; sleep 1; pkill -9 -x FishCharge; sleep 1; }
first="on .*layer [0-9] FishCharge"; auth="on .*(SecurityAgent|uthoriz|coreauth)"
stack() { sample FishCharge 1 -file t/s.txt >/dev/null 2>&1; sed -n '/main-thread/,/^$/p' t/s.txt | grep -oE "[+!:|] +[0-9]+ .*" | sed -E 's/\(in ([^)]*)\).*/(\1)/' | awk 'NR>4' | cut -c1-150 | head -${1:-45}; }
echo BEGIN
echo "#### password window"; defaults delete $ID 2>/dev/null; defaults write $ID language "${1:-ru}"
xattr -w com.apple.quarantine "00c1;$(printf %x "$(date +%s)");Safari;$(uuidgen)" t/new/FishCharge.app
open t/new/FishCharge.app
if until_win "first window" 40 "$first"; then state first; key 36; until_win "password window" 15 "$auth"; state password
  key 53; sleep 2; t/wins | grep -qE "$auth" && { echo "   Escape did not close it"; pkill SecurityAgent; sleep 2; }; state cancelled; fi
quit
echo "#### new: whole installation"
sudo security authorizationdb read $RIGHT > t/right.plist 2>/dev/null; sudo security authorizationdb write $RIGHT allow 2>&1 | tail -1
# Прежняя версия висит: установлена, запущена и не отвечает.
ditto t/new/FishCharge.app $APP; xattr -cr $APP; plutil -replace CFBundleShortVersionString -string 1.18.2 $APP/Contents/Info.plist; codesign --force --sign - $APP 2>/dev/null
open $APP; sleep 4; OLD=$(pgrep -f "^$APP/"); kill -STOP $OLD; ps -o pid=,stat=,comm= -p $OLD
open $APP; sleep 2; echo "   opened again: $(pgrep -f "^$APP/" | wc -l | tr -d ' ') copy"
open t/new/FishCharge.app; until_win "first window" 40 "$first" && key 36
T=$(now); for i in $(seq 1 100); do pgrep -f "^$APP/" | grep -qv "^$OLD$" && break; sleep 0.5; done
perl -MTime::HiRes=time -e 'printf "   installed copy started after %.1f s\n", time-shift' $T
until_win "settings" 30 "on .*layer 0 FishCharge"; sleep 2; state settings; kill -0 $OLD 2>/dev/null && echo "   OLD COPY IS STILL THERE" || echo "   old copy ended"
sudo security authorizationdb write $RIGHT < t/right.plist 2>&1 | tail -1
ls -ld $APP; xattr $APP; defaults read $ID; sudo launchctl print system/local.fishcharge.helper | grep -E "state =|path ="; ls -la "/Library/Application Support/FishCharge"
quit
echo END
for n in "${SHOTS[@]}"; do base64 -i t/$n.jpg | tr -d '\n' | fold -w 4000 | sed "s/^/@@$n@@/"; echo; done

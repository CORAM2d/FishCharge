# Весь путь первой установки: скачанная копия, кнопка «Установить», окно с паролем, настройки установленной программы.
A=$(uname -m); mkdir -p t/old t/new; echo "$A $(sw_vers -productVersion)"
swiftc Tools/tmp/wins.swift -o t/wins & sed -i '' "s/arm64-apple/$A-apple/" build.sh; bash build.sh t/new &
if [[ $A == arm64 ]]; then ( cd t/old && curl -sSfL -o a.zip https://github.com/CORAM2d/FishCharge/releases/download/v1.18.3/FishCharge-1.18.3.zip && ditto -x -k a.zip . ) &
else ( git fetch -q --depth 1 origin tag v1.18.3 && git worktree add -q /tmp/src v1.18.3 && cd /tmp/src && sed -i '' "s/arm64-apple/$A-apple/" build.sh && bash build.sh "$GITHUB_WORKSPACE/t/old" ) & fi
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
for v in new old; do
  echo "#### $v: password window"; defaults delete $ID 2>/dev/null
  xattr -w com.apple.quarantine "00c1;$(printf %x "$(date +%s)");Safari;$(uuidgen)" t/$v/FishCharge.app
  open t/$v/FishCharge.app
  if until_win "first window" 40 "$first"; then state $v-first; key 36; until_win "password window" 25 "$auth"; state $v-password; [[ $v == new ]] && stack; else state $v-nothing; stack; fi
  quit
done
echo "#### new: whole installation"
sudo security authorizationdb read $RIGHT > t/right.plist 2>/dev/null; sudo security authorizationdb write $RIGHT allow 2>&1 | tail -1
open t/new/FishCharge.app; until_win "first window" 40 "$first" && key 36
T=$(now); for i in $(seq 1 100); do ps -axo comm= | grep -q "^$APP/" && break; sleep 0.5; done
perl -MTime::HiRes=time -e 'printf "   installed copy started after %.1f s\n", time-shift' $T
until_win "settings" 30 "on .*layer 0 FishCharge"; sleep 2; state new-settings
sudo security authorizationdb write $RIGHT < t/right.plist 2>&1 | tail -1
ls -ld $APP; xattr $APP; defaults read $ID; sudo launchctl print system/local.fishcharge.helper | grep -E "state =|path ="; ls -la "/Library/Application Support/FishCharge"
quit
echo END
for n in "${SHOTS[@]}"; do base64 -i t/$n.jpg | tr -d '\n' | fold -w 4000 | sed "s/^/@@$n@@/"; echo; done

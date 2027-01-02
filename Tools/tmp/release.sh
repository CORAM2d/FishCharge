# Опубликованный архив 1.20.1 на Mac с процессором Apple: проверка файла, установка, запуск, служба, вход в систему, удаление.
V=1.20.1; SHA=5c7c16b289c170d4bba4ac255e00298e5399be2d8d81910824a9313fb070d985; mkdir -p t/new; BAD=0
swiftc Tools/tmp/wins.swift -o t/wins & swiftc -swift-version 5 Tools/tmp/openlogin.swift -o t/openlogin &
( cd t/new && curl -sSfL --retry 3 -o a.zip https://github.com/CORAM2d/FishCharge/releases/download/v$V/FishCharge-$V.zip && ditto -x -k a.zip . ) & wait
N=t/new/FishCharge.app; APP=/Applications/FishCharge.app; ID=local.fishcharge.app; H=local.fishcharge.helper
now() { perl -MTime::HiRes=time -e 'print time'; }
lim() { local s=$1; shift; perl -e 'alarm shift; exec @ARGV' "$s" "$@"; }
ok() { if [[ $2 == 0 ]]; then echo "ok   $1"; else echo "FAIL $1"; BAD=$((BAD+1)); fi; }
shot() { screencapture -x t/$1.png; sips -s format jpeg -s formatOptions 45 -Z 900 t/$1.png --out t/$1.jpg >/dev/null; SHOTS+=("$1"); }
until_win() { local t0=$(now) i; for ((i=0; i<$2*3; i++)); do t/wins | grep -qE "$3" && { perl -MTime::HiRes=time -e 'printf "     %s after %.1f s\n", $ARGV[1], time-$ARGV[0]' $t0 "$1"; return 0; }; sleep 0.3; done; return 1; }
SHOTS=()
echo BEGIN; echo "$(sysctl -n machdep.cpu.brand_string) | $(sw_vers -productVersion)"
[[ $(shasum -a 256 t/new/a.zip | cut -d' ' -f1) == "$SHA" ]]; ok "archive checksum" $?
codesign --verify --deep --strict $N; ok "signature" $?
for b in $N/Contents/MacOS/FishCharge $N/Contents/Helpers/$H; do
  echo "     $(basename $b): $(lipo -archs $b), $(vtool -show-build $b | grep -E 'minos|sdk' | xargs), $(otool -hv $b | tail -1 | xargs)"
  otool -tv $b | awk '{print $2}' | sort | uniq -c | sort -rn > t/ins.txt
  NEWER=$(awk '{print $2}' t/ins.txt | grep -E '^(bf(dot|mmla|cvt|mlal)|[us]mmla|usmmla|usdot|sudot|smstart|smstop|rdsvl|ptrue|whilel|ld1[bhwd]$|wfet|wfit|cpyf|cpym|cpye|fmopa|zero$)' | xargs)
  echo "     different instructions: $(wc -l < t/ins.txt | xargs), newer than M1: ${NEWER:-none}"; [[ -z $NEWER ]]; ok "only instructions every M chip has: $(basename $b)" $?
done
defaults write $ID language ru; xattr -w com.apple.quarantine "00c1;$(printf %x "$(date +%s)");Safari;$(uuidgen)" $N
sudo security authorizationdb write system.privilege.admin allow 2>/dev/null
open $N; until_win "first window" 60 "on .*layer [0-9] FishCharge"; ok "first start shows the setup window" $?; sleep 1; shot first
lim 8 osascript -e 'tell application "System Events" to key code 36' || echo "     keys are not allowed"
T=$(now); for i in $(seq 1 100); do pgrep -f "^$APP/" >/dev/null && break; sleep 0.5; done; pgrep -f "^$APP/" >/dev/null; ok "Install button: installed and started from Applications" $?; perl -MTime::HiRes=time -e 'printf "     after %.1f s\n", time-shift' $T
until_win "settings" 30 "on .*layer 0 FishCharge"; ok "settings window" $?; sleep 5; t/wins | grep -E "FishCharge|Item-0"; shot settings
sudo launchctl print system/$H > t/svc.txt 2>&1; ok "service is registered" $?; grep -E "state =|runs =|last exit" t/svc.txt | sed 's/^/     /'; sudo tail -2 /var/log/fishcharge.log
echo "     SMC: $(ioreg -rc AppleSMC | head -c 200 | wc -c | xargs) bytes, battery: $(ioreg -rc AppleSmartBattery | head -c 200 | wc -c | xargs) bytes"
pkill -x FishCharge; sleep 2
t/openlogin $APP; sleep 5; pgrep -f "^$APP/" >/dev/null; ok "login start: running" $?; ! t/wins | grep -qE "on .*layer 0 FishCharge"; ok "login start: no window" $?; t/wins | grep -E "FishCharge|Item-0"
CPU=$(ps -o %cpu=,rss= -p "$(pgrep -f "^$APP/" | head -1)"); echo "     cpu %, memory KB: $CPU"
sample FishCharge 1 -file t/s.txt >/dev/null 2>&1; grep -qE "main-thread" t/s.txt && grep -qE "mach_msg" t/s.txt; ok "answers, not hung" $?
pkill -x FishCharge; sleep 1
sudo bash $N/Contents/Resources/service.sh uninstall; [[ ! -e $APP && ! -e /Library/LaunchDaemons/$H.plist && ! -e "/Library/Application Support/FishCharge" ]]; ok "removed completely" $?
CR=$(ls ~/Library/Logs/DiagnosticReports /Library/Logs/DiagnosticReports 2>/dev/null | grep -i fish); [[ -z $CR ]]; ok "no crash reports $CR" $?
echo "RELEASE: $([[ $BAD == 0 ]] && echo all ok || echo $BAD FAILED)"; echo END
for n in "${SHOTS[@]}"; do base64 -i t/$n.jpg | tr -d '\n' | fold -w 4000 | sed "s/^/@@$n@@/"; echo; done
exit $((BAD > 0))

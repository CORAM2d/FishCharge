# Первый запуск опубликованного архива на Mac с процессором Apple: то самое, что откроют на M4.
V=1.19.1; mkdir -p t/new; echo "$(uname -m) $(sw_vers -productVersion)"; swiftc Tools/tmp/wins.swift -o t/wins &
( cd t/new && curl -sSfL -o a.zip https://github.com/CORAM2d/FishCharge/releases/download/v$V/FishCharge-$V.zip && shasum -a 256 a.zip && ditto -x -k a.zip . ) & wait
APP=/Applications/FishCharge.app; ID=local.fishcharge.app; SHOTS=()
now() { perl -MTime::HiRes=time -e 'print time'; }
lim() { local s=$1; shift; perl -e 'alarm shift; exec @ARGV' "$s" "$@"; }
shot() { screencapture -x t/$1.png; sips -s format jpeg -s formatOptions 55 -Z 1100 t/$1.png --out t/$1.jpg >/dev/null; SHOTS+=("$1"); }
until_win() { local t0=$(now) i; for ((i=0; i<$2*3; i++)); do t/wins | grep -qE "$3" && { perl -MTime::HiRes=time -e 'printf "   %s after %.1f s\n", $ARGV[1], time-$ARGV[0]' $t0 "$1"; return 0; }; sleep 0.3; done; echo "   no $1 in $2 s"; return 1; }
echo BEGIN; sw_vers -productVersion; lipo -archs t/new/FishCharge.app/Contents/MacOS/FishCharge; codesign --verify --deep --strict t/new/FishCharge.app && echo "signature ok"
defaults write $ID language ru; xattr -w com.apple.quarantine "00c1;$(printf %x "$(date +%s)");Safari;$(uuidgen)" t/new/FishCharge.app
sudo security authorizationdb write system.privilege.admin allow 2>&1 | tail -1
open t/new/FishCharge.app; until_win "first window" 40 "on .*layer [0-9] FishCharge"; sleep 1; t/wins | grep -E "front|FishCharge|Item-0"; shot first
lim 8 osascript -e 'tell application "System Events" to key code 36' || echo "keys are not allowed"
T=$(now); for i in $(seq 1 100); do pgrep -f "^$APP/" >/dev/null && break; sleep 0.5; done; perl -MTime::HiRes=time -e 'printf "   installed copy started after %.1f s\n", time-shift' $T
until_win "settings" 30 "on .*layer 0 FishCharge"; sleep 7; t/wins | grep -E "front|FishCharge|Item-0"; shot settings; ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i fish
echo END
for n in "${SHOTS[@]}"; do base64 -i t/$n.jpg | tr -d '\n' | fold -w 4000 | sed "s/^/@@$n@@/"; echo; done

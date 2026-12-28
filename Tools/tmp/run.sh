set -o pipefail
A=$(uname -m); mkdir -p t
sw_vers -productVersion; echo "$A"
( swiftc -O Tools/tmp/wins.swift -o t/wins ) &
if [[ $A == arm64 ]]; then
  ( cd t && curl -sSfL -o a.zip https://github.com/CORAM2d/FishCharge/releases/download/v1.18.3/FishCharge-1.18.3.zip && ditto -x -k a.zip . ) &
else
  sed -i '' "s/arm64-apple/$A-apple/" build.sh
  bash build.sh t &
fi
wait
ls t; codesign -dv t/FishCharge.app 2>&1 | grep -E "Identifier|Signature"
P() { pgrep -x FishCharge; }
shot() { screencapture -x t/$1.png; sips -s format jpeg -s formatOptions 60 -Z 1100 t/$1.png --out t/$1.jpg >/dev/null; }
state() { echo "== $1"; ps -o pid=,stat=,args= -p "$(P)" 2>&1 | cut -c1-200; t/wins; shot "$1"; }
echo BEGIN
# A. чистый Mac, на экране ничего нет
open t/FishCharge.app; sleep 5; state a-first-run
sample "$(P)" 1 -mayDie 2>/dev/null | grep -A14 "Thread_.*main-thread\|com.apple.main-thread" | head -24
pkill -x FishCharge; sleep 1
# Б. впереди большое активное окно, как «Системные настройки» после «Все равно открыть»
printf 'x\n' > t/note.txt; open -a TextEdit t/note.txt; sleep 3
osascript -e 'tell application "TextEdit" to activate' -e 'tell application "TextEdit" to set bounds of window 1 to {200, 60, 1700, 1000}' 2>&1 | head -2
sleep 1; echo "before:"; t/wins TextEdit
open -g t/FishCharge.app; sleep 5; state b-behind
echo "-- opened again"; open t/FishCharge.app; sleep 3; state b-again
pkill -x FishCharge; sleep 1
osascript -e 'tell application "TextEdit" to activate' 2>&1 | head -1; sleep 1
open t/FishCharge.app; sleep 5; state c-open-over
pkill -x FishCharge; sleep 1
# В. с меткой «скачано из интернета», одобрено пользователем
xattr -w com.apple.quarantine "00c1;$(printf %x "$(date +%s)");Safari;$(uuidgen)" t/FishCharge.app
osascript -e 'tell application "TextEdit" to activate' 2>&1 | head -1; sleep 1
open t/FishCharge.app; sleep 7; state d-quarantine
log show --last 2m --style compact --predicate 'process == "FishCharge" OR (process == "ControlCenter" AND eventMessage CONTAINS[c] "fishcharge")' 2>/dev/null | grep -iE "status|scene|menu ?bar|error|fault" | tail -25 | cut -c1-260
echo END
for n in a-first-run b-behind b-again c-open-over d-quarantine; do [[ -f t/$n.jpg ]] || { echo "missing $n"; continue; }; base64 -i t/$n.jpg | tr -d '\n' | fold -w 4000 | sed "s/^/@@$n@@/"; echo; done

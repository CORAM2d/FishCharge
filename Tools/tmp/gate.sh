# Что происходит с процессом, пока macOS решает, можно ли открыть скачанную программу, и открывается ли копия без метки «скачано».
V=1.19.1; A=$(uname -m); mkdir -p t/dl t/clean; echo "$A $(sw_vers -productVersion) $(sw_vers -buildVersion)"
swiftc Tools/tmp/wins.swift -o t/wins &
if [[ $A == arm64 ]]; then curl -sSfL -o t/dl/F.zip https://github.com/CORAM2d/FishCharge/releases/download/v$V/FishCharge-$V.zip
else FISHCHARGE_ARCH=$A bash build.sh t/build && ditto -c -k --keepParent t/build/FishCharge.app t/dl/F.zip; fi
wait; cp t/dl/F.zip t/clean/F.zip; APP=/Applications/FishCharge.app; SHOTS=()
lim() { local s=$1; shift; perl -e 'alarm shift; exec @ARGV' "$s" "$@"; }
shot() { screencapture -x t/$1.png; sips -s format jpeg -s formatOptions 55 -Z 1000 t/$1.png --out t/$1.jpg >/dev/null; SHOTS+=("$1"); }
look() { echo "== $1"; ps -axo pid=,stat=,etime=,rss=,comm= | grep "MacOS/[F]ishCharge" | cut -c1-190; local p; for p in $(pgrep -x FishCharge); do
    rm -f t/s.txt; lim 15 sample $p 1 -file t/s.txt >/dev/null 2>&1; grep -E "footprint:|_dyld_start|Thread_" t/s.txt | sort -u | head -6; lim 15 vmmap -summary $p 2>&1 | grep -iE "suspended|not started" | head -2; done
  t/wins | head -14; shot "$1"; }
logs() { echo "-- log"; lim 60 log show --last "$1" --info --style compact --predicate 'process == "syspolicyd" OR process == "CoreServicesUIAgent"' 2>/dev/null | grep -iE "fish|prompt|waiting|GK " | cut -c1-330 | tail -${2:-25}; }
quit() { pkill -9 -x FishCharge; sleep 2; pgrep -lx FishCharge; }
buttons() { lim 10 osascript -e 'tell application "System Events" to tell process "CoreServicesUIAgent" to get {name of every button of window 1, value of every static text of window 1}' 2>&1; }
echo BEGIN; csrutil status; spctl --status; sudo spctl --global-enable 2>&1 | head -3; spctl --status
echo "#### 1. downloaded, not approved"
xattr -w com.apple.quarantine "0083;$(printf %x "$(date +%s)");Safari;$(uuidgen)" t/dl/F.zip
open t/dl/F.zip; for i in $(seq 20); do sleep 1; [[ -d t/dl/FishCharge.app/Contents/_CodeSignature ]] && break; done; sleep 2; ls t/dl; xattr -l t/dl/FishCharge.app | head -5
( lim 100 open t/dl/FishCharge.app; echo "   open ended: $?" ) & sleep 7; look asking; buttons; sleep 12; look still-asking; logs 40s 40
echo "#### 2. opened again while macOS waits"; ( lim 60 open t/dl/FishCharge.app; echo "   second open ended: $?" ) & sleep 6; look opened-again
echo "#### 3. the agent with the question is gone"; pkill -9 CoreServicesUIAgent; sleep 8; look question-lost; ( lim 30 open t/dl/FishCharge.app; echo "   third open ended: $?" ) & sleep 8; look opened-after-loss; logs 25s 30
quit; echo "   after kill:"; pgrep -lx FishCharge
echo "#### 4. asked again, answered Done"; ( lim 60 open t/dl/FishCharge.app; echo "   open ended: $?" ) & sleep 7; buttons; lim 10 osascript -e 'tell application "System Events" to tell process "CoreServicesUIAgent" to click button "Done" of window 1' 2>&1 | tail -1; sleep 3; look answered-done; quit
echo "#### 5. syspolicyd does not answer"; S=$(pgrep -x syspolicyd); sudo kill -STOP $S && ps -o pid=,stat=,comm= -p $S; ( lim 40 open t/dl/FishCharge.app; echo "   open ended: $?" ) & sleep 10; look policy-stopped; sudo kill -CONT $S; sleep 6; look policy-continued; quit
echo "#### 6. same copy without the mark"; xattr -dr com.apple.quarantine t/dl/FishCharge.app; open t/dl/FishCharge.app; sleep 6; look mark-removed; quit
echo "#### 7. clean copy in Applications"; ditto -x -k t/clean/F.zip /Applications; xattr -l $APP | head -3; open $APP; sleep 6; look clean; quit
echo END
for n in "${SHOTS[@]}"; do base64 -i t/$n.jpg | tr -d '\n' | fold -w 4000 | sed "s/^/@@$n@@/"; echo; done

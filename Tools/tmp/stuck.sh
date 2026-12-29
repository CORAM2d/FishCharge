# Служба проверки macOS (syspolicyd) молчит: в каком состоянии остаётся процесс, что его освобождает, и работает ли команда для M4.
V=1.19.1; A=$(uname -m); mkdir -p t/dl; echo "$A $(sw_vers -productVersion) $(sw_vers -buildVersion)"
swiftc Tools/tmp/wins.swift -o t/wins &
if [[ $A == arm64 ]]; then curl -sSfL -o t/dl/F.zip https://github.com/CORAM2d/FishCharge/releases/download/v$V/FishCharge-$V.zip
else FISHCHARGE_ARCH=$A bash build.sh t/build && ditto -c -k --keepParent t/build/FishCharge.app t/dl/F.zip; fi
wait; APP=/Applications/FishCharge.app; SHOTS=()
lim() { local s=$1; shift; perl -e 'alarm shift; exec @ARGV' "$s" "$@"; }
shot() { screencapture -x t/$1.png; sips -s format jpeg -s formatOptions 55 -Z 1000 t/$1.png --out t/$1.jpg >/dev/null; SHOTS+=("$1"); }
look() { echo "== $1"; ps -axo pid=,stat=,etime=,rss=,comm= | grep "MacOS/[F]ishCharge" | cut -c1-150; local p; for p in $(pgrep -x FishCharge); do
    rm -f t/s.txt; lim 15 sample $p 1 -file t/s.txt >/dev/null 2>&1; grep -E "footprint:|_dyld_start|main-thread" t/s.txt | sort -u | head -4; lim 15 vmmap -summary $p 2>&1 | grep -iE "suspended|not started" | sort -u; done
  t/wins | grep -E "front|FishCharge|CoreServicesUI"; }
klog() { echo "-- log"; sudo log show --last "$1" --info --debug --style compact --predicate 'sender == "AppleSystemPolicy" OR (process == "syspolicyd" AND NOT subsystem BEGINSWITH "com.apple.network")' 2>/dev/null | grep -iE "fish|ASP|policy|scan|error" | grep -v "^Filtering" | cut -c1-270 | tail -${2:-22}; }
quit() { pkill -9 -x FishCharge; sleep 2; echo "   left after kill: $(pgrep -x FishCharge | wc -l | tr -d ' ')"; }
mark() { xattr -rw com.apple.quarantine "$1;$(printf %x "$(date +%s)");Safari;$(uuidgen)" "$2" 2>/dev/null || find "$2" -exec xattr -w com.apple.quarantine "$1;$(printf %x "$(date +%s)");Safari;$(uuidgen)" {} \; ; }
fresh() { rm -rf "$1"; mkdir -p "$1"; ditto -x -k t/dl/F.zip "$1"; }
silent() { S=$(pgrep -x syspolicyd); sudo kill -STOP $S; }
echo BEGIN; spctl --status
echo "#### A. no download mark, syspolicyd silent"; fresh t/a; silent; ( lim 50 open t/a/FishCharge.app; echo "   open ended: $?" ) & sleep 9; look a-silent
echo "   opened again:"; ( lim 20 open t/a/FishCharge.app; echo "   second open ended: $?" ) & sleep 4; ps -axo pid=,stat=,etime=,comm= | grep "MacOS/[F]ishCharge" | cut -c1-120
echo "   syspolicyd killed, macOS starts it again"; sudo kill -9 $S; sleep 9; pgrep -lx syspolicyd; look a-restarted; klog 40s; quit
echo "#### B. approved download in Applications, syspolicyd silent"; fresh t/b; mark 00c3 t/b/FishCharge.app; rm -rf $APP; mv t/b/FishCharge.app $APP; silent; ( lim 50 open $APP; echo "   open ended: $?" ) & sleep 9; look b-silent; klog 15s
echo "   syspolicyd continues"; sudo kill -CONT $S; sleep 7; look b-continued; quit
echo "#### C. the command for the M4, healthy Mac"; cat > t/fix.sh <<'FIX'
pkill -9 -x FishCharge; cd "$(mktemp -d)" && curl -fsSLO https://github.com/CORAM2d/FishCharge/releases/download/v1.19.1/FishCharge-1.19.1.zip && ditto -x -k FishCharge-1.19.1.zip . && open FishCharge.app; sleep 10
{ sw_vers -buildVersion; uptime; ps -axo pid,stat,etime,rss,comm | grep "[F]ishCharge"; ls -ldO@ /Applications/FishCharge.app; codesign --verify --deep --strict -v /Applications/FishCharge.app; spctl -a -vv /Applications/FishCharge.app; profiles status -type enrollment; systemextensionsctl list; log show --last 3m --style compact --predicate 'sender == "AppleSystemPolicy" OR process == "syspolicyd"' | grep -iE "fishcharge|would not|fail|error" | tail -40; } 2>&1 | pbcopy
FIX
if [[ $A != arm64 ]]; then sed -i '' "s#curl -fsSLO [^ ]*#cp $PWD/t/dl/F.zip FishCharge-1.19.1.zip#" t/fix.sh; fi
lim 60 zsh t/fix.sh; look c-healthy; shot c-healthy; echo "-- clipboard"; pbpaste | cut -c1-230 | head -60; quit
echo "#### D. the same command, syspolicyd silent"; silent; lim 90 zsh t/fix.sh; look d-silent; echo "-- clipboard"; pbpaste | cut -c1-230 | head -40; sudo kill -CONT $S; sleep 6; look d-continued; quit
echo END
for n in "${SHOTS[@]}"; do base64 -i t/$n.jpg | tr -d '\n' | fold -w 4000 | sed "s/^/@@$n@@/"; echo; done

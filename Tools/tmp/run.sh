# Сравнивает первый и повторный запуск 1.18.3 и новой версии на чистом Mac.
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
state() { echo "== $1"; ps -axo pid=,stat=,comm= | grep "[F]ishCharge" | cut -c1-160; t/wins; shot "$1"; }
SHOTS=()
echo BEGIN
defaults delete local.fishcharge.app 2>/dev/null
for v in old new; do
  open t/$v/FishCharge.app; sleep 4; state $v-1-first
  [[ $v == old ]] && lim 12 sample FishCharge 1 -mayDie 2>/dev/null | grep -m1 -A16 "main-thread" | cut -c1-150
  pkill -x FishCharge; sleep 1
  t/cover & C=$!; sleep 2
  open t/$v/FishCharge.app; sleep 4; state $v-2-under-cover
  open t/$v/FishCharge.app; sleep 2; state $v-3-opened-again
  pkill -x FishCharge; sleep 1; kill $C; sleep 1
done
echo "== install the service"
A2=/Applications/FishCharge.app; D=local.fishcharge.app
sudo bash t/new/FishCharge.app/Contents/Resources/service.sh install "$PWD/t/new/FishCharge.app" "$USER" && echo "service ok"
t/cover & C=$!; sleep 2; open $A2; sleep 4; state new-4-installed; pkill -x FishCharge; sleep 1
t/openlogin $A2; sleep 4; state new-5-login
open $A2; sleep 2; state new-6-login-opened-again; pkill -x FishCharge; kill $C; sleep 1
echo "== update right after the start, last check just now"
sudo plutil -replace CFBundleShortVersionString -string 1.18.2 $A2/Contents/Info.plist && sudo codesign --force --sign - $A2 2>/dev/null
defaults write $D lastVersion 1.18.2; defaults write $D lastUpdateCheck -date "$(date -u '+%Y-%m-%d %H:%M:%S +0000')"
t/openlogin $A2; T=$SECONDS
echo "== hidden icon"
t/probe alone; t/crowd 40 90 14 & sleep 3; t/probe crowded; shot crowd
ver() { plutil -extract CFBundleShortVersionString raw $A2/Contents/Info.plist; }
while [[ $(ver) == 1.18.2 && $((SECONDS-T)) -lt 80 ]]; do sleep 2; done; echo "   version after $((SECONDS-T)) s: $(ver)"; sleep 5; ps -axo pid=,comm= | grep "[F]ishCharge"
echo END
for n in "${SHOTS[@]}"; do base64 -i t/$n.jpg | tr -d '\n' | fold -w 4000 | sed "s/^/@@$n@@/"; echo; done

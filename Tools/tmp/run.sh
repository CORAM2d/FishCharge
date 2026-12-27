set -eo pipefail
A=$(uname -m); sed -i '' "s/arm64-apple/$A-apple/" build.sh
mkdir -p t; F=(); for x in Sources/App/*.swift; do [[ $x == */main.swift ]] || F+=("$x"); done
O=(-swift-version 5 -parse-as-library -target $A-apple-macos13.0)
bash build.sh build &
swiftc "${O[@]}" Tools/tmp/sheet.swift Sources/App/Icon.swift -o t/sheet &
swiftc "${O[@]}" Tools/tmp/bar.swift Sources/App/Icon.swift -o t/bar &
swiftc "${O[@]}" Tools/tmp/logic.swift Sources/Helper/SMC.swift Sources/Shared/*.swift "${F[@]}" -o t/logic &
wait; echo "BEGIN"; sw_vers -productVersion
FISHCHARGE_DEMO="66 charger normal classic x" t/logic
t/sheet t/icons.png
app() { FISHCHARGE_DEMO="80 charger $2 classic x" build/FishCharge.app/Contents/MacOS/FishCharge -language ru & P=$!; sleep 4; screencapture -x "t/$1.png"; kill $P; sleep 1; }
t/bar t/bar-light.png; app app-light normal
perl -e 'alarm 25; exec @ARGV' osascript -e 'tell application "System Events" to tell appearance preferences to set dark mode to true' || echo "osascript failed"
sleep 3; echo "style: $(defaults read -g AppleInterfaceStyle 2>&1)"
t/bar t/bar-dark.png; app app-dark normal; app app-dark-low lowpower
echo "END"
for n in app-light app-dark app-dark-low; do W=$(sips -g pixelWidth t/$n.png | awk '/pixelWidth/{print $2}'); sips --cropToHeightWidth 80 700 --cropOffset 0 $((W-700)) t/$n.png --out t/$n-c.png >/dev/null; done
python3 - <<'P'
import base64,os
for n in ("icons","bar-light","bar-dark","app-light-c","app-dark-c","app-dark-low-c"):
    f=f"t/{n}.png"
    if not os.path.exists(f): print("missing",f); continue
    b=base64.b64encode(open(f,"rb").read()).decode()
    for i in range(0,len(b),4000): print(f"@@{n}@@{b[i:i+4000]}")
P

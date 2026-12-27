#!/bin/bash
# Сборка и установка FishCharge. Запуск: bash install.sh
set -euo pipefail
cd "$(dirname "$0")"

# Сообщения: на русском, если это язык системы, иначе на английском.
SYSTEM_LANG="$(defaults read -g AppleLanguages 2>/dev/null | grep -oE '[a-z]{2}' | head -n 1 || true)"
msg() { if [[ $SYSTEM_LANG == ru ]]; then echo "$2"; else echo "$1"; fi; }

[[ "$(uname -s)" == Darwin && "$(uname -m)" == arm64 ]] || { msg "A Mac with an Apple M chip is required." "Нужен Mac с процессором Apple M."; exit 1; }
[[ $EUID -ne 0 ]] || { msg "Run without sudo: the script will ask for the password itself." "Запустите без sudo: пароль спросят сами."; exit 1; }
xcrun --find swiftc >/dev/null 2>&1 || { msg "Install the Apple tools first: xcode-select --install, then try again." "Установите инструменты Apple: xcode-select --install, затем повторите."; exit 1; }

OUT="$(mktemp -d)"
APP="$OUT/FishCharge.app"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
FLAGS=(-O -swift-version 5 -target arm64-apple-macos13.0)

msg "Compiling…" "Компиляция…"
xcrun swiftc "${FLAGS[@]}" Sources/Shared/*.swift Sources/App/*.swift -o "$APP/Contents/MacOS/FishCharge"
xcrun swiftc "${FLAGS[@]}" Sources/Shared/*.swift Sources/Helper/*.swift -o "$OUT/local.fishcharge.helper"
cp Resources/Info.plist "$APP/Contents/"
cp Resources/AppIcon.icns "$APP/Contents/Resources/"
xattr -cr "$APP"
codesign --force --sign - "$APP"
codesign --force --sign - "$OUT/local.fishcharge.helper"

msg "Installing the service (administrator password required)…" "Установка службы (нужен пароль администратора)…"
DIR="/Library/Application Support/FishCharge"
PLIST=/Library/LaunchDaemons/local.fishcharge.helper.plist
sudo launchctl bootout system/local.fishcharge.helper 2>/dev/null || true
sudo mkdir -p /Library/PrivilegedHelperTools "$DIR"
sudo chown root:wheel "$DIR"
sudo chmod 755 "$DIR"
sudo install -o root -g wheel -m 755 "$OUT/local.fishcharge.helper" /Library/PrivilegedHelperTools/
sudo install -o root -g wheel -m 644 Resources/local.fishcharge.helper.plist "$PLIST"
[[ -f "$DIR/config.json" ]] || echo '{"enabled":true,"limit":80,"resumeGap":5}' | sudo tee "$DIR/config.json" >/dev/null
sudo chown "$(id -un)" "$DIR/config.json"
sudo chmod 644 "$DIR/config.json"
# Снимаем метку «скачано из интернета»: с ней launchd может отказаться загружать службу.
sudo xattr -c "$PLIST" /Library/PrivilegedHelperTools/local.fishcharge.helper
sudo launchctl enable system/local.fishcharge.helper

# bootout завершается не сразу, поэтому несколько попыток.
STARTED=
for _ in 1 2 3 4 5; do
  sleep 2
  if sudo launchctl bootstrap system "$PLIST" 2>/dev/null; then STARTED=1; break; fi
  if sudo launchctl print system/local.fishcharge.helper >/dev/null 2>&1; then STARTED=1; break; fi
done
if [[ -z $STARTED ]]; then
  msg "The service did not start. Please send everything below:" "Служба не запустилась. Пришлите всё, что ниже:"
  sw_vers
  sudo launchctl bootstrap system "$PLIST" || true
  sudo launchctl print-disabled system | grep -i fishcharge || true
  ls -le@ "$PLIST" /Library/PrivilegedHelperTools/local.fishcharge.helper
  plutil -lint "$PLIST"
  tail -n 20 /var/log/fishcharge.log 2>/dev/null || true
  exit 1
fi

msg "Installing the app…" "Установка приложения…"
pkill -x FishCharge 2>/dev/null || true
sudo rm -rf /Applications/FishCharge.app
sudo cp -R "$APP" /Applications/
sudo chown -R "$(id -un)" /Applications/FishCharge.app
rm -rf "$OUT"
open /Applications/FishCharge.app
msg "Done. The fish icon is now in the menu bar." "Готово. Значок с рыбкой появился в строке меню."

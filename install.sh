#!/bin/bash
# Сборка и установка FishCharge из исходников. Запуск: bash install.sh
set -euo pipefail
cd "$(dirname "$0")"

# Сообщения: на русском, если это язык системы, иначе на английском.
SYSTEM_LANG="$(defaults read -g AppleLanguages 2>/dev/null | grep -oE '[a-z]{2}' | head -n 1 || true)"
msg() { if [[ $SYSTEM_LANG == ru ]]; then echo "$2"; else echo "$1"; fi; }

[[ "$(uname -s)" == Darwin && "$(uname -m)" == arm64 ]] || { msg "A Mac with an Apple M chip is required." "Нужен Mac с процессором Apple M."; exit 1; }
[[ $EUID -ne 0 ]] || { msg "Run without sudo: the script will ask for the password itself." "Запустите без sudo: пароль спросят сами."; exit 1; }
xcrun --find swiftc >/dev/null 2>&1 || { msg "Install the Apple tools first: xcode-select --install, then try again." "Установите инструменты Apple: xcode-select --install, затем повторите."; exit 1; }

OUT="$(mktemp -d)"
trap 'rm -rf "$OUT"' EXIT

msg "Compiling…" "Компиляция…"
bash build.sh "$OUT"

msg "Installing the service (administrator password required)…" "Установка службы (нужен пароль администратора)…"
sudo -v
pkill -x FishCharge 2>/dev/null || true
if ! sudo bash Resources/service.sh install "$OUT/FishCharge.app" "$(id -un)"; then
  msg "Installation failed. Please send everything above." "Установка не удалась. Пришлите всё, что выше."
  exit 1
fi

open /Applications/FishCharge.app
msg "Done. The fish icon is now in the menu bar." "Готово. Значок с рыбкой появился в строке меню."

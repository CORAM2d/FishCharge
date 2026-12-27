#!/bin/bash
# Удаление. Перед этим выключите автозапуск в настройках FishCharge.
# Сообщения: на русском, если это язык системы, иначе на английском.
SYSTEM_LANG="$(defaults read -g AppleLanguages 2>/dev/null | grep -oE '[a-z]{2}' | head -n 1 || true)"
msg() { if [[ $SYSTEM_LANG == ru ]]; then echo "$2"; else echo "$1"; fi; }
pkill -x FishCharge 2>/dev/null
sudo bash "$(dirname "$0")/Resources/service.sh" uninstall || exit 1
msg "Removed." "Удалено."

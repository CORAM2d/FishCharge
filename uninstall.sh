#!/bin/bash
# Удаление. Перед этим выключите автозапуск в настройках FishCharge.
# Сообщения: на русском, если это язык системы, иначе на английском.
SYSTEM_LANG="$(defaults read -g AppleLanguages 2>/dev/null | grep -oE '[a-z]{2}' | head -n 1 || true)"
msg() { if [[ $SYSTEM_LANG == ru ]]; then echo "$2"; else echo "$1"; fi; }
pkill -x FishCharge 2>/dev/null
sudo launchctl bootout system/local.fishcharge.helper 2>/dev/null   # служба вернёт обычную зарядку
sudo rm -f /Library/LaunchDaemons/local.fishcharge.helper.plist /Library/PrivilegedHelperTools/local.fishcharge.helper /var/log/fishcharge.log
sudo rm -rf "/Library/Application Support/FishCharge" /Applications/FishCharge.app
msg "Removed." "Удалено."

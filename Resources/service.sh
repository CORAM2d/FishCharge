#!/bin/bash
# Установка и удаление, выполняется от root. Запускают приложение и install.sh / uninstall.sh:
#   service.sh install <путь к FishCharge.app> <пользователь>
#   service.sh uninstall
# Ошибки идут в stderr: их текст приложение показывает в окне.
set -euo pipefail
export PATH=/usr/bin:/bin:/usr/sbin:/sbin

LABEL=local.fishcharge.helper
HELPER="/Library/PrivilegedHelperTools/$LABEL"
PLIST="/Library/LaunchDaemons/$LABEL.plist"
DIR="/Library/Application Support/FishCharge"
TARGET=/Applications/FishCharge.app

[[ $EUID -eq 0 ]] || { echo "service.sh must run as root" >&2; exit 1; }

install_service() {
  local app="$1" owner="$2"
  mkdir -p /Library/PrivilegedHelperTools "$DIR"
  chown root:wheel "$DIR"
  chmod 755 "$DIR"
  rm -f "$HELPER" "$PLIST"
  install -o root -g wheel -m 755 "$app/Contents/Helpers/$LABEL" "$HELPER"
  install -o root -g wheel -m 644 "$app/Contents/Resources/$LABEL.plist" "$PLIST"
  [[ -f "$DIR/config.json" ]] || echo '{"enabled":true,"limit":80,"resumeGap":5}' > "$DIR/config.json"
  chown "$owner" "$DIR/config.json"
  chmod 644 "$DIR/config.json"
  # Снимаем метку «скачано из интернета»: с ней launchd может отказаться загружать службу.
  xattr -c "$PLIST" "$HELPER"
  launchctl enable "system/$LABEL"
}

start_service() {
  # bootout завершается не сразу, поэтому несколько попыток.
  for _ in 1 2 3 4 5; do
    sleep 2
    if launchctl bootstrap system "$PLIST" 2>/dev/null; then return 0; fi
    if launchctl print "system/$LABEL" >/dev/null 2>&1; then return 0; fi
  done
  {
    sw_vers
    launchctl bootstrap system "$PLIST" || true
    launchctl print-disabled system | grep -i fishcharge || true
    ls -le@ "$PLIST" "$HELPER" || true
    plutil -lint "$PLIST" || true
    tail -n 20 /var/log/fishcharge.log 2>/dev/null || true
  } >&2
  return 1
}

copy_app() {
  local app="$1" owner="$2"
  [[ "$app" != "$TARGET" ]] || return 0
  # Сначала копия рядом, чтобы при ошибке осталась прежняя программа.
  rm -rf "$TARGET.new"
  ditto "$app" "$TARGET.new"
  xattr -cr "$TARGET.new"
  chown -R "$owner" "$TARGET.new"
  rm -rf "$TARGET"
  mv "$TARGET.new" "$TARGET"
}

case "${1:-}" in
  install)
    APP="${2:?}"; OWNER="${3:?}"
    [[ -f "$APP/Contents/Helpers/$LABEL" ]] || { echo "Service not found in $APP" >&2; exit 1; }
    id "$OWNER" >/dev/null
    launchctl bootout "system/$LABEL" 2>/dev/null || true
    install_service "$APP" "$OWNER"
    start_service
    install -o root -g wheel -m 644 "$APP/Contents/Resources/service-version" "$DIR/service-version"
    copy_app "$APP" "$OWNER"
    ;;
  uninstall)
    launchctl bootout "system/$LABEL" 2>/dev/null || true   # служба вернёт обычную зарядку
    # Служба меняла встроенный лимит macOS: вернуть прежнюю настройку. Файл создают только версии, которые знают release.
    [[ ! -f "$DIR/native-limit.json" ]] || "$HELPER" release >/dev/null 2>&1 || true
    rm -f "$PLIST" "$HELPER" /var/log/fishcharge.log
    rm -rf "$DIR" "$TARGET"
    ;;
  *)
    echo "Usage: service.sh install <app> <user> | uninstall" >&2; exit 1 ;;
esac

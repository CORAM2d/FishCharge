#!/bin/bash
# Сборка FishCharge.app со службой внутри. Запуск: bash build.sh [папка], по умолчанию build
# FISHCHARGE_ARCH=x86_64 собирает копию для снимков на Mac с Intel, сама программа рассчитана на Apple silicon.
set -euo pipefail
OUT="${1:-build}"
mkdir -p "$OUT"
OUT="$(cd "$OUT" && pwd)"
cd "$(dirname "$0")"

APP="$OUT/FishCharge.app"
HELPER="$APP/Contents/Helpers/local.fishcharge.helper"
FLAGS=(-O -swift-version 5 -target "${FISHCHARGE_ARCH:-arm64}-apple-macos13.0")

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Helpers" "$APP/Contents/Resources"
xcrun swiftc "${FLAGS[@]}" Sources/Shared/*.swift Sources/Helper/SMC.swift Sources/App/*.swift -o "$APP/Contents/MacOS/FishCharge"
xcrun swiftc "${FLAGS[@]}" Sources/Shared/*.swift Sources/Helper/*.swift -o "$HELPER"
cp Resources/Info.plist "$APP/Contents/"
cp Resources/AppIcon.icns Resources/local.fishcharge.helper.plist Resources/service.sh "$APP/Contents/Resources/"

# Отпечаток исходников службы: пароль при обновлении нужен, только если она изменилась.
cat Sources/Shared/*.swift Sources/Helper/*.swift Resources/local.fishcharge.helper.plist \
  | shasum -a 256 | cut -c1-16 > "$APP/Contents/Resources/service-version"

xattr -cr "$APP"
codesign --force --sign - "$HELPER"     # сначала вложенная служба, затем всё приложение
codesign --force --sign - "$APP"
codesign --verify --deep --strict "$APP"

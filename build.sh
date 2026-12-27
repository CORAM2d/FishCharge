#!/bin/bash
# Сборка FishCharge.app со службой внутри. Запуск: bash build.sh [папка], по умолчанию build
set -euo pipefail
cd "$(dirname "$0")"

OUT="${1:-build}"
APP="$OUT/FishCharge.app"
HELPER="$APP/Contents/Helpers/local.fishcharge.helper"
FLAGS=(-O -swift-version 5 -target arm64-apple-macos13.0)

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Helpers" "$APP/Contents/Resources"
xcrun swiftc "${FLAGS[@]}" Sources/Shared/*.swift Sources/App/*.swift -o "$APP/Contents/MacOS/FishCharge"
xcrun swiftc "${FLAGS[@]}" Sources/Shared/*.swift Sources/Helper/*.swift -o "$HELPER"
cp Resources/Info.plist "$APP/Contents/"
cp Resources/AppIcon.icns Resources/local.fishcharge.helper.plist "$APP/Contents/Resources/"
xattr -cr "$APP"

# Подпись ad hoc: сначала вложенная служба, затем вся программа.
codesign --force --sign - "$HELPER"
codesign --force --sign - "$APP"
codesign --verify --strict --deep "$APP"

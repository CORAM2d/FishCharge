#!/bin/bash
# Снимки окна настроек для GitHub. Запуск: bash Tools/screenshots.sh [папка]
set -euo pipefail
OUT="${1:-screenshots}"
mkdir -p "$OUT"
OUT="$(cd "$OUT" && pwd)"
cd "$(dirname "$0")/.."

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
APP="$WORK/FishCharge.app/Contents"
mkdir -p "$APP/MacOS"
cp Resources/Info.plist "$APP/"

SOURCES=(Tools/screenshots.swift Sources/Shared/*.swift)
for file in Sources/App/*.swift; do
  [[ "$file" == */main.swift ]] || SOURCES+=("$file")
done
xcrun swiftc -swift-version 5 -parse-as-library -target arm64-apple-macos13.0 "${SOURCES[@]}" -o "$APP/MacOS/FishCharge"
"$APP/MacOS/FishCharge" "$OUT"

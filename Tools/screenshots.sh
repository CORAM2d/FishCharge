#!/bin/bash
# Снимки программы для GitHub. Сначала bash build.sh, затем: bash Tools/screenshots.sh [папка]
set -euo pipefail
OUT="${1:-screenshots}"
mkdir -p "$OUT"
OUT="$(cd "$OUT" && pwd)"
cd "$(dirname "$0")/.."

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
APP="$PWD/build/FishCharge.app"
ARCH="$(uname -m)"
if [[ "$ARCH" != arm64 ]]; then
  # На Mac с Intel готовая программа не запустится, поэтому снимаем её копию из того же кода.
  FISHCHARGE_ARCH="$ARCH" bash build.sh "$WORK/app"
  APP="$WORK/app/FishCharge.app"
fi
xcrun swiftc -swift-version 5 -parse-as-library -target "$ARCH-apple-macos13.0" \
  Tools/screenshots.swift Sources/App/Icon.swift -o "$WORK/screenshots"
"$WORK/screenshots" "$APP" "$OUT"

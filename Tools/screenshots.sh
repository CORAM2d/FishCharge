#!/bin/bash
# Снимки программы для GitHub. Сначала bash build.sh, затем: bash Tools/screenshots.sh [папка]
set -euo pipefail
OUT="${1:-screenshots}"
mkdir -p "$OUT"
OUT="$(cd "$OUT" && pwd)"
cd "$(dirname "$0")/.."

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
xcrun swiftc -swift-version 5 -parse-as-library -target arm64-apple-macos13.0 \
  Tools/screenshots.swift Sources/App/Icon.swift -o "$WORK/screenshots"
"$WORK/screenshots" "$PWD/build/FishCharge.app" "$OUT"

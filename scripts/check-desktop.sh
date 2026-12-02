#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cmake -S "$ROOT/desktop" -B "$ROOT/work/native-desktop" -DCMAKE_BUILD_TYPE=Debug
cmake --build "$ROOT/work/native-desktop" --parallel
if [ "${SMOKE_TEST:-0}" = 1 ]; then
  temp="$(mktemp -d)"
  trap 'rm -rf "$temp"' EXIT
  set +e
  XDG_CONFIG_HOME="$temp" QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software timeout 10 "$ROOT/work/native-desktop/obsidian-shell" > "$temp/smoke.log" 2>&1
  code=$?
  set -e
  cat "$temp/smoke.log"
  [ "$code" = 124 ] || exit 1
  if grep -Ei 'binding loop|ReferenceError|TypeError|failed to load|is not a type' "$temp/smoke.log"; then exit 1; fi
fi

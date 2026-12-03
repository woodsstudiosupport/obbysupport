#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VERSION="2026.05.1"
WORK="$ROOT/work"
SOURCE="$WORK/buildroot"
ARCHIVE="$WORK/buildroot-$VERSION.tar.xz"
mkdir -p "$WORK"
for cmd in make gcc g++ wget tar python3 sha256sum; do command -v "$cmd" >/dev/null || { echo "Missing host tool: $cmd"; exit 1; }; done
if [ ! -f "$SOURCE/Makefile" ]; then
  echo "Fetching Buildroot $VERSION"
  wget -O "$ARCHIVE" "https://buildroot.org/downloads/buildroot-$VERSION.tar.xz"
  mkdir -p "$SOURCE"
  tar -xJf "$ARCHIVE" -C "$SOURCE" --strip-components=1
fi
PROFILE="${PROFILE:-console}"
case "$PROFILE" in console|graphics) ;; *) echo "Unknown profile: $PROFILE" >&2; exit 1;; esac
OUT="$WORK/output-$PROFILE"
mkdir -p "$OUT"
cd "$SOURCE"
brmake() { make O="$OUT" BR2_EXTERNAL="$ROOT/buildroot-external" "$@"; }
if [ ! -f "$OUT/.config" ]; then
  brmake qemu_x86_64_defconfig
  # Override upstream QEMU defaults without depending on nonstandard config tools.
  sed -i -e '/^BR2_TARGET_GENERIC_HOSTNAME=/d' \
         -e '/^BR2_TARGET_GENERIC_ISSUE=/d' \
         -e '/^BR2_ROOTFS_OVERLAY=/d' "$OUT/.config"
  {
    printf 'BR2_TARGET_GENERIC_HOSTNAME="obsidian"\n'
    printf 'BR2_TARGET_GENERIC_ISSUE="Clover Splash Obsidian Developer Preview 0.9.0"\n'
    printf 'BR2_ROOTFS_OVERLAY="%s"\n' "$ROOT/board/obsidian/x86_64/rootfs-overlay"
  } >> "$OUT/.config"
  if [ "$PROFILE" = graphics ]; then
    cat "$ROOT/buildroot-external/configs/graphics.fragment" >> "$OUT/.config"
    cat "$ROOT/buildroot-external/configs/live.fragment" >> "$OUT/.config"
  fi
  brmake olddefconfig
fi
if [ "$PROFILE" = graphics ]; then
  for symbol in BR2_PACKAGE_QT6BASE BR2_PACKAGE_QT6BASE_GUI BR2_PACKAGE_QT6BASE_NETWORK BR2_PACKAGE_QT6DECLARATIVE BR2_PACKAGE_QT6WAYLAND BR2_PACKAGE_WESTON BR2_PACKAGE_OBSIDIAN_SHELL; do
    grep -qx "$symbol=y" "$OUT/.config" || { echo "Graphics preflight failed: $symbol was disabled by Kconfig" >&2; exit 1; }
  done
fi
brmake -j"${JOBS:-$(nproc)}"
if [ "$PROFILE" = graphics ] && [ ! -x "$OUT/target/usr/bin/obsidian-shell" ]; then echo "Graphical shell missing from target" >&2; exit 1; fi
echo "Images: $OUT/images"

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
cd "$SOURCE"
if [ ! -f .config ]; then
  make qemu_x86_64_defconfig
  ./utils/config --set-str BR2_TARGET_GENERIC_HOSTNAME obsidian
  ./utils/config --set-str BR2_TARGET_GENERIC_ISSUE "Clover Splash Obsidian Developer Preview 0.1.0"
  ./utils/config --set-str BR2_ROOTFS_OVERLAY "$ROOT/board/obsidian/x86_64/rootfs-overlay"
  make olddefconfig
fi
make -j"${JOBS:-$(nproc)}"
echo "Images: $SOURCE/output/images"

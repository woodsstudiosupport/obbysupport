#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IMAGES="$ROOT/work/output-graphics/images"
for file in bzImage rootfs.ext2; do
  [ -f "$IMAGES/$file" ] || { echo "Missing $file: run PROFILE=graphics bash scripts/build.sh" >&2; exit 1; }
done
BOOT_FLAGS=""
if [ "${OBSIDIAN_AUTOSTART:-0}" = 1 ]; then BOOT_FLAGS="obsidian.graphics=1"; fi
exec qemu-system-x86_64 -M pc -m 4096 -smp 4 \
  -kernel "$IMAGES/bzImage" \
  -drive "file=$IMAGES/rootfs.ext2,if=virtio,format=raw,snapshot=on" \
  -append "rootwait root=/dev/vda console=ttyS0 console=tty1 $BOOT_FLAGS" \
  -device virtio-vga -vga none -serial stdio -netdev user,id=n0 -device virtio-net-pci,netdev=n0

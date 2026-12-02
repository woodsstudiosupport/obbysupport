#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IMAGES="$ROOT/work/buildroot/output/images"
for file in bzImage rootfs.ext2; do
  [ -f "$IMAGES/$file" ] || { echo "Missing $file: run ./scripts/build.sh first"; exit 1; }
done
exec qemu-system-x86_64 -M pc -m 1024 -smp 2 \
  -kernel "$IMAGES/bzImage" \
  -drive "file=$IMAGES/rootfs.ext2,if=virtio,format=raw" \
  -append "rootwait root=/dev/vda console=ttyS0 console=tty1" \
  -nographic -netdev user,id=n0 -device virtio-net-pci,netdev=n0

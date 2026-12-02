#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# Requires a separately built initramfs containing the full live system.
IMAGES="$ROOT/work/output-graphics/images"
for cmd in grub-mkrescue xorriso; do command -v "$cmd" >/dev/null || { echo "Missing $cmd" >&2; exit 1; }; done
for f in bzImage rootfs.cpio.gz; do test -s "$IMAGES/$f" || { echo "Missing $f; build a live initramfs first" >&2; exit 1; }; done
STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT
mkdir -p "$STAGE/boot/grub" "$ROOT/work/releases"
cp "$IMAGES/bzImage" "$IMAGES/rootfs.cpio.gz" "$STAGE/boot/"
cat > "$STAGE/boot/grub/grub.cfg" <<'EOF'
set timeout=5
menuentry "Obsidian experimental live console" {
    linux /boot/bzImage rdinit=/sbin/init console=tty0 console=ttyS0,115200
    initrd /boot/rootfs.cpio.gz
}
menuentry "Obsidian experimental graphical session" {
    linux /boot/bzImage rdinit=/sbin/init console=tty0 obsidian.graphics=1
    initrd /boot/rootfs.cpio.gz
}
EOF
OUT="$ROOT/work/releases/obsidian-0.9.0-experimental-live.iso"
grub-mkrescue -o "$OUT" "$STAGE"
sha256sum "$OUT" > "$OUT.sha256"

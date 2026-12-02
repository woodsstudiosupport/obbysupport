#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROFILE="${PROFILE:-graphics}"
case "$PROFILE" in graphics|console) ;; *) exit 1;; esac
IMAGES="$ROOT/work/output-$PROFILE/images"
DEST="$ROOT/work/releases"
mkdir -p "$DEST"
for f in bzImage rootfs.ext2; do test -s "$IMAGES/$f" || { echo "Missing built image: $f" >&2; exit 1; }; done
STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT
cp "$IMAGES/bzImage" "$IMAGES/rootfs.ext2" "$STAGE/"
printf 'Clover Splash Obsidian 0.9.0\nProfile: %s\nExperimental QEMU image; not an installer.\n' "$PROFILE" > "$STAGE/README.txt"
(cd "$STAGE"; sha256sum bzImage rootfs.ext2 > SHA256SUMS)
tar -C "$STAGE" -czf "$DEST/obsidian-0.9.0-$PROFILE-qemu.tar.gz" .
(cd "$DEST"; sha256sum "obsidian-0.9.0-$PROFILE-qemu.tar.gz" > "obsidian-0.9.0-$PROFILE-qemu.tar.gz.sha256")

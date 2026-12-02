#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ISO="${ISO:-$ROOT/work/releases/obsidian-0.9.0-experimental-live.iso}"
: "${OVMF_CODE:?Set OVMF_CODE to the path of an x86-64 OVMF firmware image}"
: "${OVMF_VARS:?Set OVMF_VARS to the matching OVMF variable template}"
for f in "$ISO" "$OVMF_CODE" "$OVMF_VARS"; do test -s "$f" || { echo "Missing $f" >&2; exit 1; }; done
TEMP="$(mktemp -d)"
trap 'rm -rf "$TEMP"' EXIT
cp "$OVMF_VARS" "$TEMP/vars.fd"
qemu-system-x86_64 -machine q35 -m 6144 -smp 4 \
  -drive if=pflash,format=raw,readonly=on,file="$OVMF_CODE" \
  -drive if=pflash,format=raw,file="$TEMP/vars.fd" \
  -cdrom "$ISO" -boot d -vga virtio -serial stdio -nic user

#!/bin/sh
set -eu
failed=0
if [ "$(uname -m)" != x86_64 ]; then echo "Unsupported architecture"; failed=1; fi
if [ ! -d /sys/firmware/efi ]; then echo "UEFI boot not detected"; failed=1; fi
for tool in lsblk blkid cryptsetup sgdisk mkfs.vfat mkfs.ext4; do
    if ! command -v "$tool" >/dev/null 2>&1; then echo "Missing: $tool"; failed=1; fi
done
if [ "$failed" -ne 0 ]; then exit 1; fi
echo "Basic prerequisites present. No disk changes performed."

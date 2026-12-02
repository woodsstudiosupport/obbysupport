#!/bin/sh
# Read-only inventory; never partitions or mounts a device.
set -eu
if ! command -v lsblk >/dev/null 2>&1; then
    echo "Installer requires util-linux lsblk" >&2
    exit 1
fi
lsblk --json --bytes --output NAME,PATH,TYPE,SIZE,MODEL,TRAN,RM,RO,MOUNTPOINTS

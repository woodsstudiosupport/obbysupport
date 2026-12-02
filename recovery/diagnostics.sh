#!/bin/sh
# Local read-only diagnostics. No upload or repair actions.
set -eu
echo "Obsidian Recovery Diagnostics"
uname -srmo
cat /proc/cmdline
cat /proc/meminfo
if command -v lsblk >/dev/null 2>&1; then lsblk -o NAME,SIZE,TYPE,RO,MOUNTPOINTS; fi
if command -v blkid >/dev/null 2>&1; then blkid || true; fi

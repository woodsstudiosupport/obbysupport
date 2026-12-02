#!/bin/sh
set -eu
if [ "$(id -u)" -eq 0 ]; then
    echo "Refusing to run desktop as root" >&2
    exit 1
fi
umask 077
export XDG_RUNTIME_DIR="$(mktemp -d /tmp/obsidian-session.XXXXXXXX)"
trap 'rm -rf -- "$XDG_RUNTIME_DIR"' EXIT
export QT_QPA_PLATFORM=wayland
export XDG_SESSION_TYPE=wayland
weston --config=/etc/obsidian/weston.ini "$@"

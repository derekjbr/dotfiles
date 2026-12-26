#!/usr/bin/env bash
set -u

lock_file="${XDG_RUNTIME_DIR:-/tmp}/eldergrove-wifi-panel.lock"
exec 9>"$lock_file"
flock -n 9 || exit 0

export LD_PRELOAD="/usr/lib/libgtk4-layer-shell.so${LD_PRELOAD:+:$LD_PRELOAD}"
exec /usr/bin/python "$HOME/.config/waybar/scripts/wifi-panel.py"

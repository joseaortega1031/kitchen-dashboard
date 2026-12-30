#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DASHBOARD_DIR="$(dirname "$SCRIPT_DIR")"

DISPLAY_OUTPUT=HDMI-A-1
WAYLAND_DISPLAY="${WAYLAND_DISPLAY:-wayland-0}"

CONFIG_FILE="$DASHBOARD_DIR/config/kiosk.env"

if [[ -f "$CONFIG_FILE" ]]; then
    source "$CONFIG_FILE"
fi

export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
export WAYLAND_DISPLAY

echo "[$(date '+%Y-%m-%d %H:%M:%S')] Turning display off"

wlr-randr --output "$DISPLAY_OUTPUT" --off

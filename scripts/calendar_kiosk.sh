#!/usr/bin/env bash

set -euo pipefail

# Determine project directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DASHBOARD_DIR="$(dirname "$SCRIPT_DIR")"

# Default configuration
DASHBOARD_PORT=8765
WAYLAND_DISPLAY="${WAYLAND_DISPLAY:-wayland-0}"
DEVICE_SCALE_FACTOR=1.5
DISABLE_GPU=true
STARTUP_DELAY=10
RESTART_DELAY=5
SERVER_TIMEOUT=60

# Load local configuration
CONFIG_FILE="$DASHBOARD_DIR/config/kiosk.env"

if [[ -f "$CONFIG_FILE" ]]; then
    source "$CONFIG_FILE"
fi

DASHBOARD_URL="http://127.0.0.1:${DASHBOARD_PORT}"

# Configure Wayland session
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
export WAYLAND_DISPLAY
export XDG_SESSION_TYPE=wayland

# Logging
LOG_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/kitchen-dashboard"
mkdir -p "$LOG_DIR"

exec >> "$LOG_DIR/kiosk.log" 2>&1

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*"
}

# Prevent duplicate kiosk processes
exec 9>"$XDG_RUNTIME_DIR/kitchen-dashboard.lock"

if ! flock -n 9; then
    log "Kitchen Dashboard is already running."
    exit 0
fi

# Detect Chromium executable
if command -v chromium >/dev/null 2>&1; then
    BROWSER="chromium"
elif command -v chromium-browser >/dev/null 2>&1; then
    BROWSER="chromium-browser"
else
    log "ERROR: Chromium is not installed."
    exit 1
fi

SERVER_PID=""

cleanup() {
    if [[ -n "$SERVER_PID" ]]; then
        kill "$SERVER_PID" 2>/dev/null || true
    fi
}

trap cleanup EXIT
trap 'exit 0' INT TERM

log "Starting Kitchen Dashboard"
log "Dashboard directory: $DASHBOARD_DIR"
log "Dashboard URL: $DASHBOARD_URL"

sleep "$STARTUP_DELAY"

# Refuse to start if the configured port is already in use
if ! python3 - "$DASHBOARD_PORT" <<'PORT_CHECK'
import socket
import sys

with socket.socket() as sock:
    try:
        sock.bind(("127.0.0.1", int(sys.argv[1])))
    except OSError:
        sys.exit(1)
PORT_CHECK
then
    log "ERROR: Port $DASHBOARD_PORT is already in use."
    exit 1
fi

log "Starting local HTTP server"

python3 -m http.server "$DASHBOARD_PORT" \
    --bind 127.0.0.1 \
    --directory "$DASHBOARD_DIR" \
    9>&- &

SERVER_PID=$!

# Wait for web server
ELAPSED=0

until curl -fsS --max-time 2 "$DASHBOARD_URL/index.html" >/dev/null 2>&1; do
    if (( ELAPSED >= SERVER_TIMEOUT )); then
        log "ERROR: Dashboard server failed to start."
        exit 1
    fi

    sleep 2
    ELAPSED=$((ELAPSED + 2))
done

log "Dashboard server is ready"

# Chromium arguments
BROWSER_ARGS=(
    --ozone-platform=wayland
    --noerrdialogs
    --disable-infobars
    --disable-session-crashed-bubble
    --kiosk
    "--force-device-scale-factor=$DEVICE_SCALE_FACTOR"
)

if [[ "$DISABLE_GPU" == "true" ]]; then
    BROWSER_ARGS+=(--disable-gpu)
fi

# Launch Chromium and restart if it exits
while true; do
    log "Launching Chromium"

    "$BROWSER" \
        "${BROWSER_ARGS[@]}" \
        "$DASHBOARD_URL" 9>&- || true

    log "Chromium exited. Restarting in $RESTART_DELAY seconds."
    sleep "$RESTART_DELAY"
done

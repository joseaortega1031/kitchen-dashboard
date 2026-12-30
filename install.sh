#!/usr/bin/env bash

set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
AUTOSTART_FILE="${XDG_CONFIG_HOME:-$HOME/.config}/labwc/autostart"
LOG_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/kitchen-dashboard"

PACKAGES=(
    chromium
    python3
    curl
    wlr-randr
    cron
    labwc
    bash
    git
    util-linux
)

COMMANDS=(
    chromium
    python3
    curl
    wlr-randr
    crontab
    flock
    git
)

echo "========================================"
echo "      Kitchen Dashboard Installer"
echo "========================================"
echo

# Do not run the installer as root
if [[ "$EUID" -eq 0 ]]; then
    echo "Run this installer as your regular desktop user."
    exit 1
fi

check_dependencies() {
    local missing=0

    for cmd in "${COMMANDS[@]}"; do
        if command -v "$cmd" >/dev/null 2>&1; then
            echo "PASS: $cmd"
        else
            echo "MISSING: $cmd"
            missing=1
        fi
    done

    return "$missing"
}

check_scripts() {
    for script in "$PROJECT_DIR"/scripts/*.sh; do
        bash -n "$script" || return 1
        echo "PASS: $(basename "$script")"
    done
}

# Read-only validation mode
if [[ "${1:-}" == "--check" ]]; then
    echo "Checking dependencies..."
    check_dependencies

    echo
    echo "Checking shell scripts..."
    check_scripts

    echo
    echo "Checking configuration files..."

    for file in index.html config.example.js config/kiosk.env.example; do
        if [[ ! -f "$PROJECT_DIR/$file" ]]; then
            echo "MISSING: $file"
            exit 1
        fi
        echo "PASS: $file"
    done

    echo
    echo "Validation complete. No changes were made."
    exit 0
fi

if [[ $# -gt 0 ]]; then
    echo "Usage: bash install.sh [--check]"
    exit 1
fi

# Install dependencies
echo "[1/5] Checking dependencies..."

if ! check_dependencies; then
    echo "Installing required packages..."
    sudo apt-get update
    sudo apt-get install -y "${PACKAGES[@]}"
    check_dependencies
fi

# Create configuration files
echo
echo "[2/5] Preparing configuration..."

if [[ ! -f "$PROJECT_DIR/config.js" ]]; then
    cp "$PROJECT_DIR/config.example.js" \
       "$PROJECT_DIR/config.js"
    echo "Created config.js"
else
    echo "Existing config.js preserved"
fi

if [[ ! -f "$PROJECT_DIR/config/kiosk.env" ]]; then
    cp "$PROJECT_DIR/config/kiosk.env.example" \
       "$PROJECT_DIR/config/kiosk.env"
    echo "Created kiosk.env"
else
    echo "Existing kiosk.env preserved"
fi

chmod 600 "$PROJECT_DIR/config.js"
chmod 600 "$PROJECT_DIR/config/kiosk.env"

# Prepare scripts
echo
echo "[3/5] Preparing scripts..."

check_scripts
chmod +x "$PROJECT_DIR"/scripts/*.sh
mkdir -p "$LOG_DIR"

# Load scheduling settings
source "$PROJECT_DIR/config/kiosk.env"

# Configure automatic startup
echo
echo "[4/5] Automatic startup"

read -r -p "Launch dashboard automatically at login? [y/N]: " answer

if [[ "$answer" =~ ^[Yy]$ ]]; then
    mkdir -p "$(dirname "$AUTOSTART_FILE")"
    touch "$AUTOSTART_FILE"

    cp "$AUTOSTART_FILE" \
       "$AUTOSTART_FILE.backup.$(date +%s)"

    if ! grep -Fq '# BEGIN KITCHEN DASHBOARD' "$AUTOSTART_FILE"; then
        {
            echo
            echo "# BEGIN KITCHEN DASHBOARD"
            printf 'bash %q &\n' "$PROJECT_DIR/scripts/calendar_kiosk.sh"
            echo "# END KITCHEN DASHBOARD"
        } >> "$AUTOSTART_FILE"

        echo "Automatic startup configured."
    else
        echo "Kitchen Dashboard startup entry already exists."
    fi
else
    echo "Automatic startup skipped."
fi

# Configure display schedule
echo
echo "[5/5] Display power schedule"

echo "Screen on:  ${SCREEN_ON_HOUR:-6}:${SCREEN_ON_MINUTE:-0}"
echo "Screen off: ${SCREEN_OFF_HOUR:-22}:${SCREEN_OFF_MINUTE:-0}"

read -r -p "Enable scheduled display control? [y/N]: " answer

if [[ "$answer" =~ ^[Yy]$ ]]; then

    # Cron paths must not contain unsupported characters
    if [[ "$PROJECT_DIR$LOG_DIR" == *%* ||
          "$PROJECT_DIR$LOG_DIR" == *\"* ||
          "$PROJECT_DIR$LOG_DIR" == *'$'* ||
          "$PROJECT_DIR$LOG_DIR" == *'`'* ||
          "$PROJECT_DIR$LOG_DIR" == *\\* ||
          "$PROJECT_DIR$LOG_DIR" == *$'\n'* ]]; then
        echo "Unsupported characters in cron paths."
        exit 1
    fi

    valid_time() {
        [[ "$1" =~ ^([0-9]|[01][0-9]|2[0-3])$ &&
           "$2" =~ ^([0-9]|[0-5][0-9])$ ]]
    }

    if ! valid_time "${SCREEN_ON_HOUR:-6}" "${SCREEN_ON_MINUTE:-0}" ||
       ! valid_time "${SCREEN_OFF_HOUR:-22}" "${SCREEN_OFF_MINUTE:-0}"; then
        echo "Invalid screen schedule in kiosk.env."
        exit 1
    fi

    CRON_TMP="$(mktemp)"
    trap 'rm -f "$CRON_TMP"' EXIT

    crontab -l > "$CRON_TMP" 2>/dev/null || true

    cp "$CRON_TMP" "$LOG_DIR/crontab.backup.$(date +%s)"

    sed -i '/^# BEGIN KITCHEN DASHBOARD$/,/^# END KITCHEN DASHBOARD$/d' "$CRON_TMP"

    {
        echo "# BEGIN KITCHEN DASHBOARD"

        echo "${SCREEN_ON_MINUTE:-0} ${SCREEN_ON_HOUR:-6} * * * /bin/bash \"$PROJECT_DIR/scripts/screen-on.sh\" >> \"$LOG_DIR/screen.log\" 2>&1"

        echo "${SCREEN_OFF_MINUTE:-0} ${SCREEN_OFF_HOUR:-22} * * * /bin/bash \"$PROJECT_DIR/scripts/screen-off.sh\" >> \"$LOG_DIR/screen.log\" 2>&1"

        echo "# END KITCHEN DASHBOARD"
    } >> "$CRON_TMP"

    crontab "$CRON_TMP"

    sudo systemctl enable --now cron

    echo "Display schedule configured."
else
    echo "Display scheduling skipped."
fi

echo
echo "========================================"
echo "        Installation Complete"
echo "========================================"
echo
echo "Project: $PROJECT_DIR"
echo "Logs:    $LOG_DIR"
echo
echo "Next steps:"
echo "1. Customize config.js with your calendar settings."
echo "2. Customize config/kiosk.env for your hardware."
echo "3. Sign into Google Calendar in Chromium if needed."
echo "4. Start the dashboard or log out and back in if autostart is enabled."
echo
echo "Manual startup:"
printf 'bash %q\n' "$PROJECT_DIR/scripts/calendar_kiosk.sh"

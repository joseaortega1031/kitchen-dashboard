#!/usr/bin/env bash

set -euo pipefail

AUTOSTART_FILE="${XDG_CONFIG_HOME:-$HOME/.config}/labwc/autostart"
LOG_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/kitchen-dashboard"

if [[ "$EUID" -eq 0 ]]; then
echo "Run this uninstaller as your regular desktop user."
exit 1
fi

echo "========================================"
echo "     Kitchen Dashboard Uninstaller"
echo "========================================"
echo
echo "This removes managed autostart and cron entries."
echo "Project files, personal settings and packages will be preserved."
echo

read -r -p "Continue? [y/N]: " answer

if [[ ! "$answer" =~ ^[Yy]$ ]]; then
echo "Uninstall cancelled."
exit 0
fi

mkdir -p "$LOG_DIR"
Remove managed autostart entry
if [[ -f "$AUTOSTART_FILE" ]] &&
grep -Fq '# BEGIN KITCHEN DASHBOARD' "$AUTOSTART_FILE"; then

cp "$AUTOSTART_FILE" 
"$AUTOSTART_FILE.backup.$(date +%s)"

sed -i '/^# BEGIN KITCHEN DASHBOARD$/,/^# END KITCHEN DASHBOARD$/d' "$AUTOSTART_FILE"

echo "Managed autostart entry removed."
else
echo "No managed autostart entry found."
fi
Remove managed cron entries
CRON_TMP="$(mktemp)"
trap 'rm -f "$CRON_TMP"' EXIT

if crontab -l > "$CRON_TMP" 2>/dev/null &&
grep -Fq '# BEGIN KITCHEN DASHBOARD' "$CRON_TMP"; then

cp "$CRON_TMP" "$LOG_DIR/crontab.backup.$(date +%s)"

sed -i '/^# BEGIN KITCHEN DASHBOARD$/,/^# END KITCHEN DASHBOARD$/d' "$CRON_TMP"

crontab "$CRON_TMP"

echo "Managed cron entries removed."
else
echo "No managed cron entries found."
fi

echo
echo "Uninstall complete."
echo "Your configuration and project files have been preserved."
echo "An already running dashboard is not stopped by this script."
echo "Log out or reboot to end the existing desktop session."

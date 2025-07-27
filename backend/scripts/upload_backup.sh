#!/bin/bash
set -euo pipefail

BACKUP_DIR="$(dirname "$0")/../backups"
LATEST_BACKUP=$(ls -t "$BACKUP_DIR"/backup_*.zip 2>/dev/null | head -n1)
if [[ -z "$LATEST_BACKUP" ]]; then
    echo "[ERROR] No backup found!"
    exit 1
fi

# ارفع لجوجل درايف أو Telegram أو أي API
echo "[Upload] $LATEST_BACKUP - customize this part for Drive/API."
bash "$(dirname "$0")/send_social_backup.sh" "$LATEST_BACKUP" || true

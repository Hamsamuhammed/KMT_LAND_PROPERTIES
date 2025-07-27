#!/bin/bash
set -euo pipefail

BACKUP_DIR="$(dirname "$0")/../backups"
SRC_DB="$(dirname "$0")/../kmt_land_properties.db"
DATE=$(date +%Y%m%d_%H%M%S)

mkdir -p "$BACKUP_DIR"
if [[ -f "$SRC_DB" ]]; then
    cp "$SRC_DB" "$BACKUP_DIR/backup_$DATE.db"
    zip -j "$BACKUP_DIR/backup_$DATE.zip" "$BACKUP_DIR/backup_$DATE.db"
    rm "$BACKUP_DIR/backup_$DATE.db"
    echo "[Backup] Created: $BACKUP_DIR/backup_$DATE.zip"
    # Send to Telegram (optional)
    bash "$(dirname "$0")/send_social_backup.sh" "$BACKUP_DIR/backup_$DATE.zip" || echo "[TG] Telegram upload skipped"
else
    echo "[Backup] Database not found: $SRC_DB"
    exit 1
fi

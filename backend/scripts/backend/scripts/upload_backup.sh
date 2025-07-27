#!/usr/bin/env bash
set -euo pipefail
cd "$HOME/KMT_LAND_PROPERTIES/backups"
LATEST_BACKUP=$(ls -t kmt_land_properties_backup_*.zip | head -n1)
if [ -z "$LATEST_BACKUP" ]; then
  echo "[ERROR] No backup file found!"
  exit 1
fi
rclone copy "$LATEST_BACKUP" gdrive:/KMT LAND PROPERTIES_Backup/
echo "[OK] Uploaded $LATEST_BACKUP to Google Drive."

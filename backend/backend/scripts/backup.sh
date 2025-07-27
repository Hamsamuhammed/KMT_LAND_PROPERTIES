#!/bin/bash
set -e
BACKUP_DIR="backend/backups"
DB_PATH="backend/app/KMT_LAND_PROPERTIES.db"
TIMESTAMP=$(date +%Y-%m-%d_%H-%M)
DEST="$BACKUP_DIR/backup_$TIMESTAMP.db"

mkdir -p "$BACKUP_DIR"
cp "$DB_PATH" "$DEST"
echo "✅ Backup done: $DEST"

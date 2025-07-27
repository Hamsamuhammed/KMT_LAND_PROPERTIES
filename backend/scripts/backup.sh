#!/bin/bash
DB_FILE="KMT_LAND_PROPERTIES.db"
BACKUP_DIR="backups"
NOW=$(date +"%Y%m%d_%H%M%S")
mkdir -p $BACKUP_DIR
cp $DB_FILE $BACKUP_DIR/backup_$NOW.db
echo "تم أخذ نسخة احتياطية في $BACKUP_DIR/backup_$NOW.db"

#!/bin/bash
DATE=$(date +"%Y%m%d-%H%M")
BACKUP_DIR="data"
DB_FILE="Aqario.db"
BACKUP_FILE="backup-Aqario-$DATE.zip"

zip -r $BACKUP_FILE $DB_FILE
mv $BACKUP_FILE $BACKUP_DIR/
echo "Backup created: $BACKUP_DIR/$BACKUP_FILE"

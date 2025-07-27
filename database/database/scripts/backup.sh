#!/bin/bash
set -e
TIMESTAMP=$(date +%F-%H-%M)
pg_dump $DATABASE_URL > ../backups/backup-$TIMESTAMP.sql
echo "Backup done to backups/backup-$TIMESTAMP.sql"

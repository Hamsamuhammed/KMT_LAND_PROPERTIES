#!/usr/bin/env bash
DATE=$(date +%Y-%m-%d_%H-%M-%S)
ZIP_FILE="kmt_land_properties_backup_$DATE.zip"
zip -r "$ZIP_FILE" KMT_LAND_PROPERTIES_property/
mv "$ZIP_FILE" ~/kmt_land_properties_backup/
cd ~/kmt_land_properties_backup/
git add "$ZIP_FILE"
git commit -m "Backup on $DATE"
git push origin main
echo "[OK] Backup pushed to GitHub!"

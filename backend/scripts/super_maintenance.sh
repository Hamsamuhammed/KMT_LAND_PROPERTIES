#!/usr/bin/env bash
set -e
echo "🔄 سوبر صيانة وصيانة المشروع بالكامل..."
bash cleanup_project.sh
bash check_scripts.sh
bash fix_everything.sh
bash daily_backup.sh
bash upload_backup.sh
bash auto_update.sh
bash healthcheck.sh
echo "✅ [SUPER] كل حاجة تمام، المشروع جهز للانطلاق!"

#!/usr/bin/env bash
set -e
SCRIPTS_DIR="backend/scripts"
echo "🚀 بدء تثبيت السكربتات تلقائيًا..."

mkdir -p $SCRIPTS_DIR

for file in auto_backup.sh upload_backup.sh cleanup_project.sh update_images.sh fix_project.sh \
            upload_backup_to_github.sh healthcheck.sh fix_everything.sh merge_and_export.sh \
            mega_export.sh init_kmt_land_properties_structure.sh init_models_session.sh run_all.sh check_scripts.sh
do
    if [ -f "KMT_LAND_SCRIPTS/$file" ]; then
        cp "KMT_LAND_SCRIPTS/$file" "$SCRIPTS_DIR/$file"
        chmod +x "$SCRIPTS_DIR/$file"
        echo "✅ [$file] جاهز"
    else
        echo "❗ [$file] مفقود من ZIP"
    fi
done

echo "🟢 تم توزيع كل السكربتات وصلاحيات التنفيذ!"

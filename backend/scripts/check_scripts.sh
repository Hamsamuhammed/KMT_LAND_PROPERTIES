#!/bin/bash
set -euo pipefail

NEEDED="auto_backup.sh send_social_backup.sh cleanup_project.sh update_images.sh fix_project.sh upload_backup.sh upload_backup_to_github.sh healthcheck.sh fix_everything.sh merge_and_export.sh mega_export.sh init_kmt_land_properties_structure.sh init_models_session.sh run_all.sh check_scripts.sh"
MISSING=0
for S in $NEEDED; do
    if [ ! -f "$(dirname "$0")/$S" ]; then
        echo "❌ MISSING: $(dirname "$0")/$S"
        MISSING=1
    fi
done
if [ $MISSING -eq 0 ]; then
    echo "[Check] All scripts present!"
else
    echo "[!] Some scripts missing."
    exit 1
fi

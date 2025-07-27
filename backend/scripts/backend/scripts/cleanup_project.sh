#!/usr/bin/env bash
echo "---- Cleaning Project Structure ----"
mkdir -p backend/scripts
for s in auto_backup.sh upload_backup.sh update_images.sh cleanup_project.sh upload_backup_to_github.sh fix_project.sh fix_everything.sh healthcheck.sh merge_and_export.sh mega_export.sh init_kmt_land_properties_structure.sh init_models_session.sh run_all.sh check_scripts.sh; do
  if [ -f "$s" ]; then
    mv "$s" backend/scripts/
    echo "[Moved] $s to backend/scripts/"
  fi
done
chmod +x backend/scripts/*.sh 2>/dev/null
echo "[OK] Scripts moved & permissions fixed."

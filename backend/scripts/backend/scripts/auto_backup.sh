#!/usr/bin/env bash
set -euo pipefail
cd "$HOME/KMT_LAND_PROPERTIES"
TS=$(date +%Y%m%d_%H%M%S)
OUT="kmt_land_properties_backup_${TS}.zip"
tar czf "$OUT" \
  --exclude='./frontend/node_modules' \
  --exclude='./frontend/.next' \
  --exclude='./frontend/.git' \
  --exclude='./backend/venv' \
  backend frontend kmt_land_properties.db uploads static scripts
mkdir -p backups
mv "$OUT" backups/
echo "[OK] Backup saved to backups/$OUT"

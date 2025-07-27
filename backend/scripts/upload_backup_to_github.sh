#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")/.."
git add backups/
git commit -m "Auto backup: $(date)"
git push origin main
echo "[GitHub] Backup pushed!"

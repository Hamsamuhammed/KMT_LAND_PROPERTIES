#!/usr/bin/env bash
set -euo pipefail
cd "$HOME/KMT_LAND_PROPERTIES/frontend/public/images"
rclone copy mydrive:"KMT Land Properties/public_images" .
unzip -o public_images_kmt.zip -d .
echo "[OK] Images updated!"

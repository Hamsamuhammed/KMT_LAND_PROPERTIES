#!/bin/bash
set -euo pipefail

IMG_DIR="$HOME/KMT_LAND_PROPERTIES/frontend/public/images"
ZIP_NAME="public_images_kmt.zip"
DRIVE_PATH="mydrive:KMT Land Properties/$ZIP_NAME"

mkdir -p "$IMG_DIR"
cd "$IMG_DIR" || exit 1

# استخدمي rclone مع Google Drive
rclone copy "$DRIVE_PATH" .
unzip -o "$ZIP_NAME" -d .
echo "[Images] Updated images successfully!"

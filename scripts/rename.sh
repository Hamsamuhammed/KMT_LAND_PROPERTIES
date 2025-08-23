#!/bin/bash
set -e

ROOT=~/Aqario
echo "[*] Renaming KMT_LAND_PROPERTIES -> Aqario"

# Text replacements
find $ROOT -type f \( -name "*.ts" -o -name "*.tsx" -o -name "*.json" -o -name "*.md" -o -name "*.env*" -o -name "*.js" \) \
  -exec sed -i 's/KMT_LAND_PROPERTIES/Aqario/g' {} +

find $ROOT -type f \( -name "*.ts" -o -name "*.tsx" -o -name "*.json" -o -name "*.md" -o -name "*.env*" -o -name "*.js" \) \
  -exec sed -i 's/KMT Land Properties/Aqario/g' {} +

echo "[✓] Done renaming all files."

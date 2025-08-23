#!/usr/bin/env bash
set -euo pipefail
ROOT="${HOME}/Aqario"
from1="KMT_LAND_PROPERTIES"
from2="KMT Land Properties"
to="Aqario"

echo "[*] Replacing '$from1'/'$from2' → '$to' under $ROOT"
mapfile -t GLOB <<<"*.ts *.tsx *.js *.mjs *.cjs *.json *.md *.env* *.yml *.yaml *.html *.css"
for pat in "${GLOB[@]}"; do
  find "$ROOT" -type f -name "$pat" -print0 | xargs -0 -r sed -i \
    -e "s/${from1}/${to}/g" \
    -e "s/${from2}/${to}/g" \
    -e "s/KMT\-LAND\-PROPERTIES/${to}/g"
done
echo "[✓] Done."

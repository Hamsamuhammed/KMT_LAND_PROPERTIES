#!/usr/bin/env bash
set -Eeuo pipefail

# اشتغلي من جذر المشروع
ROOT="$(pwd)"

echo "🔎 replacing brand names…"
# استبعاد مجلدات كبيرة
EXCLUDES=( -path "./node_modules/*" -o -path "./**/node_modules/*" -o -path "./.git/*" )

# استهدف كل الملفات النصية الشائعة
find "$ROOT" \( -name "*.ts" -o -name "*.tsx" -o -name "*.js" -o -name "*.mjs" -o -name "*.json" -o -name "*.md" -o -name "*.yml" -o -name "*.yaml" -o -name "*.conf" -o -name "*.env" -o -name "Dockerfile" \) \
  -and \( ! -path "*/node_modules/*" -a ! -path "*/.git/*" \) \
  -print0 | while IFS= read -r -d '' f; do
  sed -i \
    -e 's/Aqario/Aqario/g' \
    -e 's/Aqario/Aqario/g' \
    -e 's/Aqario/Aqario/g' \
    "$f" || true
done

echo "✅ brand text replaced."

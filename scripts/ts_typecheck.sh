#!/usr/bin/env bash
set -euo pipefail
ROOT="${AQARIO_ROOT:-$HOME/Aqario}"
cd "$ROOT"

if ! command -v npx >/dev/null 2>&1; then
  echo "ERROR: Node.js/npm/npx not available"; exit 2
fi

# حاول تستخدم tsconfig أقرب خدمة ويب/API
if [ -f "tsconfig.json" ]; then
  npx tsc -p tsconfig.json --noEmit
elif [ -f "services/web/tsconfig.json" ]; then
  npx tsc -p services/web/tsconfig.json --noEmit
elif [ -f "services/api/tsconfig.json" ]; then
  npx tsc -p services/api/tsconfig.json --noEmit
else
  echo "No tsconfig found, skipping TS typecheck"
  exit 0
fi
echo "✅ Typecheck passed"

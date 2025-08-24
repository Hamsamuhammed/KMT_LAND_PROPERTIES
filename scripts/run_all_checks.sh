#!/usr/bin/env bash
set -euo pipefail
ROOT="${AQARIO_ROOT:-$HOME/Aqario}"
cd "$ROOT"
mkdir -p logs
OUT="logs/dev-checks-$(date +%Y%m%d-%H%M%S).log"
echo "== ESLint ==" | tee -a "$OUT"
npx eslint . --ext .js,.jsx,.ts,.tsx || true | tee -a "$OUT"
echo "== Prettier ==" | tee -a "$OUT"
npx prettier . --check || true | tee -a "$OUT"
echo "== Typecheck ==" | tee -a "$OUT"
npx tsc --noEmit || true | tee -a "$OUT"
echo "📄 Log: $OUT"

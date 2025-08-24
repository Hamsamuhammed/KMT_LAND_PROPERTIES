#!/usr/bin/env bash
set -euo pipefail
ROOT="${AQARIO_ROOT:-$HOME/Aqario}"
LOG_DIR="$ROOT/logs"
mkdir -p "$LOG_DIR"
STAMP="$(date +%Y%m%d-%H%M%S)"
RUN_LOG="$LOG_DIR/run-all-$STAMP.log"

exec > >(tee -a "$RUN_LOG") 2>&1

echo "===== RUN ALL START $(date) ====="
echo "ROOT=$ROOT"
echo "Node: $(node -v 2>/dev/null || echo n/a) | NPM: $(npm -v 2>/dev/null || echo n/a) | Python: $(python3 -V 2>/dev/null || echo n/a)"

cd "$ROOT"

# Dev autofix
if [ -x scripts/js_autofix.sh ]; then
  echo "== JS AutoFix =="
  bash scripts/js_autofix.sh || true
fi
if [ -x scripts/py_autofix.sh ]; then
  echo "== Py AutoFix =="
  bash scripts/py_autofix.sh || true
fi

# Checks
if [ -x scripts/run_all_checks.sh ]; then
  echo "== Dev Checks =="
  bash scripts/run_all_checks.sh || true
fi

# Marketing pipelines
for p in google_sheets.py retargeting_export.py facebook_sync.py snapchat_sync.py; do
  if [ -f "services/marketing/$p" ]; then
    echo "== Run $p =="
    python3 "services/marketing/$p" || true
  fi
done

echo "===== RUN ALL END $(date) ====="
echo "$RUN_LOG"

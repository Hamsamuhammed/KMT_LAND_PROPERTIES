#!/usr/bin/env bash
set -euo pipefail
ROOT="${AQARIO_ROOT:-$HOME/Aqario}"
cd "$ROOT"
npm ls prettier >/dev/null 2>&1 || npm i -D prettier >/dev/null 2>&1 || true
npx prettier . --check || true
echo "ℹ️ Prettier check finished"

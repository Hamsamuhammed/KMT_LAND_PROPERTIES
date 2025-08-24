#!/usr/bin/env bash
set -euo pipefail
ROOT="${AQARIO_ROOT:-$HOME/Aqario}"
cd "$ROOT"
npm ls eslint >/dev/null 2>&1 || npm i -D eslint @typescript-eslint/parser @typescript-eslint/eslint-plugin eslint-config-next >/dev/null 2>&1 || true
npx eslint . --ext .js,.jsx,.ts,.tsx || true
echo "ℹ️ ESLint check finished"

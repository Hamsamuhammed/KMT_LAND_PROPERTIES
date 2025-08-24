#!/usr/bin/env bash
set -euo pipefail
ROOT="${AQARIO_ROOT:-$HOME/Aqario}"
cd "$ROOT"
pip install -U ruff isort black >/dev/null 2>&1 || true
ruff check app services scripts --fix || true
isort app services scripts || true
black app services scripts || true
echo "✅ Python autofix done"

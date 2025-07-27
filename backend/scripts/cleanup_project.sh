#!/bin/bash
set -euo pipefail

echo "---- Cleaning Project Structure ----"
PROJECT_DIR="$(dirname "$0")/.."

find "$PROJECT_DIR" -name '*.pyc' -delete
find "$PROJECT_DIR" -type d -name '__pycache__' -exec rm -rf {} +
rm -rf "$PROJECT_DIR"/logs/* "$PROJECT_DIR"/tmp/* 2>/dev/null || true

echo "[Clean] Removed .pyc, __pycache__, logs, tmp."

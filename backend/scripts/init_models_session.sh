#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")/.."
python3 create_tables.py || echo "[Init] Couldn't run create_tables.py!"
echo "[Init] Models & Session created."

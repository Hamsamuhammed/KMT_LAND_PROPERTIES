#!/usr/bin/env bash
set -euo pipefail
bash scripts/js_autofix.sh
bash scripts/py_autofix.sh
echo "✅ All autofix done"

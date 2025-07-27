#!/bin/bash
set -euo pipefail

API_URL="http://localhost:8000/health"
if curl -sf "$API_URL"; then
    echo "[Health] ✅ API is healthy."
else
    echo "[Health] ❌ API DOWN!"
    exit 1
fi

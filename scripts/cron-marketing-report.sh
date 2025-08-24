#!/usr/bin/env bash
set -euo pipefail
OUT="$HOME/Aqario/services/marketing/reports"
mkdir -p "$OUT"
curl -fsS http://localhost:3000/api/marketing/report/weekly -o /dev/null || true
echo "[cron] weekly report hit at $(date)"

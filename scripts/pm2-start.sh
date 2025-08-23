#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
API="$ROOT/services/api"
WEB="$ROOT/services/web"

pm2 delete aqario-api aqario-web || true
PORT=4000 pm2 start --name aqario-api --cwd "$API" npm -- run dev
PORT=3000 pm2 start --name aqario-web --cwd "$WEB" npm -- run dev
pm2 save

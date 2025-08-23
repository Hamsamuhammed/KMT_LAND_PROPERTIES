#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd -P)"
API="$ROOT/services/api"
WEB="$ROOT/services/web"
API_PORT="${API_PORT:-4000}"
WEB_PORT="${WEB_PORT:-3000}"
say(){ printf "\033[1;32m[*]\033[0m %s\n" "$*"; }
say "🚀 Starting Aqario (API:$API_PORT Web:$WEB_PORT)"
pkill -f "next dev" 2>/dev/null || true
pkill -f "tsx watch" 2>/dev/null || true
API_CMD="cd \"$API\" && PORT=\"$API_PORT\" npm run dev"
WEB_CMD="cd \"$WEB\" && PORT=\"$WEB_PORT\" npm run dev"
if command -v npx >/dev/null 2>&1 && npx --yes concurrently -v >/dev/null 2>&1; then
  npx --yes concurrently --names "API,WEB" --prefix-colors "blue,magenta" "$API_CMD" "$WEB_CMD"
else
  bash -lc "$API_CMD" & API_PID=$!
  sleep 2
  bash -lc "$WEB_CMD" & WEB_PID=$!
  trap 'kill ${API_PID:-0} ${WEB_PID:-0} 2>/dev/null || true' INT TERM
  wait
fi

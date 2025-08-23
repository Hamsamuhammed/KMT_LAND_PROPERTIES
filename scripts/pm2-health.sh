#!/usr/bin/env bash
set -u
ROOT="$HOME/Aqario"
LOG_DIR="$ROOT/logs"
HEALTH_LOG="$LOG_DIR/pm2-health.log"
mkdir -p "$LOG_DIR"
ts(){ date +"%Y-%m-%d %H:%M:%S"; }
ok=true

echo "---- $(ts) Health run ----" >> "$HEALTH_LOG"

api=$(curl -fsS --max-time 5 http://localhost:4000/api/health 2>>"$HEALTH_LOG" || echo "")
web=$(curl -fsS --max-time 5 http://localhost:3000/ 2>>"$HEALTH_LOG" || echo "")
proxy=$(curl -fsS --max-time 5 http://localhost:3000/api/health 2>>"$HEALTH_LOG" || echo "")

[[ "$api" == *"ok"* ]] || ok=false
[[ -n "$web" ]] || ok=false
[[ "$proxy" == *"ok"* ]] || ok=false

if $ok; then
  echo "$(ts) ✅ OK" >> "$HEALTH_LOG"
  exit 0
else
  echo "$(ts) ❌ FAIL" >> "$HEALTH_LOG"
  exit 1
fi

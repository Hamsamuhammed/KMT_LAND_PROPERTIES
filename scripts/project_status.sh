#!/usr/bin/env bash
set -euo pipefail
ROOT="${AQARIO_ROOT:-$HOME/Aqario}"
LOG_DIR="$ROOT/logs"
mkdir -p "$LOG_DIR"
STAMP="$(date +%Y%m%d-%H%M%S)"
OUT="$LOG_DIR/status-$STAMP.txt"

api_health() { curl -fsS --max-time 3 http://localhost:4000/api/health || true; }
web_health() { curl -fsS --max-time 3 http://localhost:3000/ || true; }
proxy_health(){ curl -fsS --max-time 3 http://localhost:3000/api/health || true; }

{
  echo "===== PROJECT STATUS @ $(date) ====="
  echo
  echo "## Versions"
  echo "Node: $(node -v 2>/dev/null || echo n/a)"
  echo "NPM : $(npm -v 2>/dev/null || echo n/a)"
  echo "PNPM: $(pnpm -v 2>/dev/null || echo n/a)"
  echo "Python: $(python3 -V 2>/dev/null || echo n/a)"
  echo
  echo "## PM2"
  pm2 status || true
  echo
  echo "## Health Checks"
  echo "API   (4000): $(api_health | head -c 200 | tr -d '\n')"
  echo
  echo "WEB   (3000): $( [ -n "$(web_health)" ] && echo OK || echo FAIL )"
  echo
  echo "PROXY (3000/api/health): $(proxy_health | head -c 200 | tr -d '\n')"
  echo
  echo "## Git"
  ( git rev-parse --is-inside-work-tree >/dev/null 2>&1 \
    && echo "Branch: $(git rev-parse --abbrev-ref HEAD)" \
    && echo "Commit: $(git rev-parse --short HEAD 2>/dev/null || echo n/a)" \
    && echo "Dirty : $(test -n "$(git status --porcelain 2>/dev/null)" && echo YES || echo NO)" ) || echo "Not a git repo"
  echo
  echo "## Environment files"
  for f in services/api/.env services/web/.env.local .env; do
    [ -f "$ROOT/$f" ] && echo "FOUND: $f" || echo "MISSING: $f"
  done
  echo
  echo "## Disk / Memory"
  df -h | sed -n '1,5p'
  echo
  free -m || true
  echo
  echo "## Recent Logs"
  echo "Last run-all log:"
  ls -1t "$LOG_DIR"/run-all-*.log 2>/dev/null | head -n 1 | xargs -r tail -n 50 || echo "No run-all logs yet"
} > "$OUT"

echo "$OUT"

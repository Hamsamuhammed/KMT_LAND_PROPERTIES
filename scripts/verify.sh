#!/usr/bin/env bash
set -euo pipefail
ok(){ printf "\033[1;32m[OK]\033[0m %s\n" "$*"; }
bad(){ printf "\033[1;31m[FAIL]\033[0m %s\n" "$*"; }

API=$(curl -sS -m 5 -o /dev/null -w "%{http_code}" http://localhost:4000/api/health || true)
WEB=$(curl -sS -m 5 -o /dev/null -w "%{http_code}" http://localhost:3000 || true)
PROXY=$(curl -sS -m 5 -o /dev/null -w "%{http_code}" http://localhost:3000/api/health || true)

[ "$API" = "200" ] && ok "API /api/health 200" || bad "API not healthy ($API)"
[ "$WEB" = "200" ] && ok "Web / 200" || bad "Web not ready ($WEB)"
[ "$PROXY" = "200" ] && ok "Web proxy /api/health → API works" || bad "Proxy failed ($PROXY)"

echo "PM2:"
pm2 status || true

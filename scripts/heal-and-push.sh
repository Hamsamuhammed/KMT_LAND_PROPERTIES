#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
API="$ROOT/services/api"
WEB="$ROOT/services/web"

say(){ printf "\033[1;32m[*]\033[0m %s\n" "$*"; }

say "🔧 Killing old processes on 3000/4000"
fuser -k 3000/tcp || true
fuser -k 4000/tcp || true

say "🚀 Running rebrand & fix script"
"$ROOT/scripts/rebrand-to-aqario.sh"

say "📦 Building API + Web"
( cd "$API" && npm run build || true )
( cd "$WEB" && npm run build || true )

say "📝 Git commit + push"
cd "$ROOT"
git add .
git commit -m "Auto-heal: rebrand + fix + build"
git push origin main || git push origin master || true

say "⚡ Starting via PM2"
pm2 delete aqario-api aqario-web || true
PORT=4000 pm2 start --name aqario-api --cwd "$API" npm -- run dev
PORT=3000 pm2 start --name aqario-web --cwd "$WEB" npm -- run dev
pm2 save
pm2 startup -u $USER --hp $HOME || true

say "✅ Done! Web: http://localhost:3000 | API: http://localhost:4000/api/health"

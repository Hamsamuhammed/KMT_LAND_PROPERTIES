# ~/Aqario/scripts/heal-all.sh
#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
API_DIR="$ROOT/services/api"
WEB_DIR="$ROOT/services/web"
API_PORT="${API_PORT:-4000}"
WEB_PORT="${WEB_PORT:-3000}"

say(){ printf "\033[1;32m[*]\033[0m %s\n" "$*"; }
warn(){ printf "\033[1;33m[!]\033[0m %s\n" "$*"; }
err(){ printf "\033[1;31m[x]\033[0m %s\n" "$*" >&2; }
exists(){ command -v "$1" >/dev/null 2>&1; }

wait_ok(){ # wait_ok <url> <secs>
  local url="$1"; local t="${2:-30}"; local i=0
  while [ $i -lt "$t" ]; do
    if curl -sSf -o /dev/null "$url"; then return 0; fi
    sleep 1; i=$((i+1))
  done
  return 1
}

say "Root: $ROOT"

# ---------- 1) تأمين ملفات الـWEB (rewrites + middleware + package.json) ----------
say "تهيئة next.config.mjs مع rewrites للبروكسي..."
cat > "$WEB_DIR/next.config.mjs" <<'JS'
/** @type {import('next').NextConfig} */
const nextConfig = {
  async rewrites() {
    return [
      { source: "/api/:path*", destination: "http://localhost:4000/api/:path*" }
    ];
  }
};
export default nextConfig;
JS

say "كتابة middleware.ts الإحتياطي (يعمل rewrite كذلك)..."
mkdir -p "$WEB_DIR/src"
cat > "$WEB_DIR/src/middleware.ts" <<'TS'
import { NextRequest, NextResponse } from "next/server";
export function middleware(req: NextRequest) {
  if (req.nextUrl.pathname.startsWith("/api/")) {
    const url = new URL(req.nextUrl.pathname + req.nextUrl.search, "http://localhost:4000");
    return NextResponse.rewrite(url);
  }
  return NextResponse.next();
}
export const config = { matcher: ["/api/:path*"] };
TS

# تأكيد سكريبتات package.json للويب
if [ -f "$WEB_DIR/package.json" ]; then
  say "ضبط سكربتات web package.json (dev/start)..."
  node - <<'NODE' "$WEB_DIR/package.json"
const fs=require('fs'), p=process.argv[2], j=JSON.parse(fs.readFileSync(p,'utf8'));
j.scripts = { ...(j.scripts||{}), dev:"next dev", build:"next build", start:"next start -p ${PORT:-3000}" };
fs.writeFileSync(p, JSON.stringify(j,null,2));
NODE
fi

# ---------- 2) تأكيد ملف index.ts للـAPI (لو اتشال بالخطأ) ----------
if [ ! -f "$API_DIR/src/server/index.ts" ]; then
  say "إنشاء API src/server/index.ts (صحة احتياطية)..."
  mkdir -p "$API_DIR/src/server" "$API_DIR/src/routes"
  cat > "$API_DIR/src/server/index.ts" <<'TS'
import express from "express";
import cors from "cors";
const app = express();
app.use(cors());
app.use(express.json());
app.get("/api/health", (_req,res)=>res.json({ok:true, service:"api"}));
app.get("/api/properties", (_req,res)=>res.json([
  { id:1, title:"Modern Apartment", price:2500000, location:"New Cairo"},
  { id:2, title:"Villa with Garden", price:8000000, location:"Sheikh Zayed"},
]));
const PORT = process.env.PORT || 4000;
app.listen(PORT, ()=>console.log(`[API] http://localhost:${PORT}`));
TS
fi

# ---------- 3) إغلاق أي بورتات متشبثة ----------
say "تحرير البورتات $API_PORT/$WEB_PORT..."
if exists fuser; then fuser -k "${API_PORT}/tcp" 2>/dev/null || true; fuser -k "${WEB_PORT}/tcp" 2>/dev/null || true; fi
if exists lsof; then kill -9 $(lsof -ti tcp:$API_PORT) 2>/dev/null || true; kill -9 $(lsof -ti tcp:$WEB_PORT) 2>/dev/null || true; fi

# ---------- 4) تشغيل/إعادة تشغيل PM2 بالـcwd الصحيح ----------
say "تشغيل/إعادة تشغيل API تحت PM2..."
if pm2 describe aqario-api >/dev/null 2>&1; then
  PORT="$API_PORT" pm2 restart aqario-api --update-env
else
  PORT="$API_PORT" pm2 start --name aqario-api --cwd "$API_DIR" npm -- run dev
fi

say "تشغيل/إعادة تشغيل Web تحت PM2..."
if pm2 describe aqario-web >/dev/null 2>&1; then
  PORT="$WEB_PORT" pm2 restart aqario-web --update-env
else
  PORT="$WEB_PORT" pm2 start --name aqario-web --cwd "$WEB_DIR" npm -- run dev
fi

pm2 save >/dev/null || true

# ---------- 5) Health checks ----------
API_HEALTH="http://localhost:${API_PORT}/api/health"
WEB_ROOT="http://localhost:${WEB_PORT}"
WEB_VIA_PROXY="http://localhost:${WEB_PORT}/api/health"

say "انتظار API: $API_HEALTH ..."
wait_ok "$API_HEALTH" 40 || { err "API لم يجهز بعد."; pm2 logs aqario-api --lines 50; exit 1; }
say "✅ API OK"

say "انتظار Web: $WEB_ROOT ..."
wait_ok "$WEB_ROOT" 60 || { err "الويب لم يجهز بعد."; pm2 logs aqario-web --lines 50; exit 1; }
say "✅ Web OK"

say "اختبار البروكسي عبر الويب: $WEB_VIA_PROXY ..."
if curl -sSf "$WEB_VIA_PROXY" | grep -q '"ok":true'; then
  say "🎉 البروكسي يعمل بنجاح (/api/* -> :$API_PORT)"
else
  warn "البروكسي لم يرجع ok=true — هنعرض آخر لوجز الويب:"
  pm2 logs aqario-web --lines 60
  exit 1
fi

echo
say "تم الإصلاح بالكامل ✅"
echo "Web : $WEB_ROOT"
echo "API : $API_HEALTH"

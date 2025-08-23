#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd -P)"
WEB_DIR="$ROOT/services/web"
API_DIR="$ROOT/services/api"
API_PORT="${API_PORT:-4000}"
WEB_PORT="${WEB_PORT:-3000}"

say(){ printf "\033[1;32m[*]\033[0m %s\n" "$*"; }
warn(){ printf "\033[1;33m[!]\033[0m %s\n" "$*"; }
exists(){ command -v "$1" >/dev/null 2>&1; }

say "Root: $ROOT"
mkdir -p "$WEB_DIR/src/app" "$WEB_DIR/src/lib"

# 1) ثبّت أو حدّث .env.local
echo "NEXT_PUBLIC_API_URL=http://localhost:${API_PORT}/api" > "$WEB_DIR/.env.local"
echo "API_PORT=${API_PORT}" >> "$WEB_DIR/.env.local"

# 2) عدّل الصفحة: استعمل NEXT_PUBLIC_API_URL بدل /api/health المحلي
PAGE="$WEB_DIR/src/app/page.tsx"
if [ -f "$PAGE" ]; then
  # استبدال أي fetch('/api/health') إلى البيئة
  sed -i \
    -e 's#fetch("/api/health"#fetch((process.env.NEXT_PUBLIC_API_URL || "http://localhost:'"$API_PORT"'/api") + "/health"#g' \
    -e 's#fetch(`/api/health`#fetch((process.env.NEXT_PUBLIC_API_URL || "http://localhost:'"$API_PORT"'/api") + "/health"#g' \
    "$PAGE" || true
fi

# 3) أضف rewrites للـ Next (بروكسي لأي /api/* للباك)
cat > "$WEB_DIR/next.config.mjs" <<'JS'
/** @type {import('next').NextConfig} */
const nextConfig = {
  reactStrictMode: true,
  async rewrites() {
    const port = process.env.API_PORT || '4000';
    return [
      {
        source: '/api/:path*',
        destination: `http://localhost:${port}/api/:path*`
      }
    ];
  }
};
export default nextConfig;
JS

# 4) تأكيد ملفات الواجهة الأساسية (لو اتشالت بالغلط)
[ -f "$WEB_DIR/src/app/layout.tsx" ] || cat > "$WEB_DIR/src/app/layout.tsx" <<'TSX'
import "./globals.css";
import type { Metadata } from "next";
export const metadata: Metadata = { title: "Aqario", description: "AI-powered real estate hub" };
export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (<html lang="en"><body>{children}</body></html>);
}
TSX

[ -f "$WEB_DIR/src/app/globals.css" ] || cat > "$WEB_DIR/src/app/globals.css" <<'CSS'
:root{--bg:#0b1220;--fg:#e8eefc;--muted:#9fb1d6;--accent:#66e0a3}
*{box-sizing:border-box} html,body{margin:0;height:100%}
body{background:var(--bg);color:var(--fg);font-family:ui-sans-serif,system-ui}
.container{max-width:1100px;margin:0 auto;padding:24px}
.hero{padding:48px 0}.btn{display:inline-flex;gap:8px;align-items:center;border:0;border-radius:10px;background:#2563eb;color:#fff;padding:10px 16px;cursor:pointer}
.card{background:#0f172a;border:1px solid #1f2a44;border-radius:16px;padding:16px}
.grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(260px,1fr));gap:16px}
.badge{display:inline-block;background:#1f2a44;border-radius:999px;color:#cbd5e1;padding:4px 10px;font-size:12px}
.footer{opacity:.7;margin-top:40px}
CSS

# 5) ثبّت dependecies (لو اتغيرت) وبناؤها سريع
say "Installing web deps (if needed)…"
( cd "$WEB_DIR" && npm i )

# 6) نظّف أي بروس قديم شابك على البورتات
say "Freeing ports ${API_PORT}/${WEB_PORT} & killing leftovers…"
if exists fuser; then fuser -k "${API_PORT}/tcp" 2>/dev/null || true; fuser -k "${WEB_PORT}/tcp" 2>/dev/null || true; fi
pkill -f "next dev" 2>/dev/null || true
pkill -f "tsx watch" 2>/dev/null || true

# 7) شَغِّل عبر PM2 بشكل سليم (بدون --prefix)
npm -g ls pm2 >/dev/null 2>&1 || npm i -g pm2

# لو فيه عمليات بنفس الاسم شغالة، امسحها
pm2 delete aqario-api >/dev/null 2>&1 || true
pm2 delete aqario-web >/dev/null 2>&1 || true

# شغّل
pm2 start npm --name aqario-api --cwd "$API_DIR" -- run dev -- --port "$API_PORT"
pm2 start npm --name aqario-web --cwd "$WEB_DIR" -- run dev -- --port "$WEB_PORT"
pm2 save

say "All set ✅"
echo "Web:  http://localhost:${WEB_PORT}"
echo "API:  http://localhost:${API_PORT}/api/health"
echo
echo "Logs ->  pm2 logs"

#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd -P)"
WEB="$ROOT/apps/web"
API="$ROOT/services/api"

echo "[*] Project root: $ROOT"

# -------- 0) فكّ التداخل Aqario/Aqario لو موجود --------
if [ -d "$ROOT/Aqario" ]; then
  echo "[*] Flatten nested Aqario/…"
  shopt -s dotglob nullglob
  for p in "$ROOT/Aqario"/*; do
    [ -e "$ROOT/$(basename "$p")" ] || mv "$p" "$ROOT/"
  done
  rmdir "$ROOT/Aqario" || true
fi

# -------- 1) تهيئة مجلد الويب --------
mkdir -p "$WEB/src/app" "$WEB/src/components/ui"

# globals.css
if [ ! -f "$WEB/src/app/globals.css" ]; then
  cat > "$WEB/src/app/globals.css" <<'CSS'
@tailwind base;
@tailwind components;
@tailwind utilities;
/* مكان مناسب لإضافاتك على مستوى التطبيق */
CSS
fi

# layout.tsx (نكتبه جاهز بصيغة App Router)
cat > "$WEB/src/app/layout.tsx" <<'TSX'
import "./globals.css";
import type { Metadata } from "next";

export const metadata: Metadata = { title: "Aqario" };

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="ar" dir="rtl">
      <body className="min-h-screen bg-white">{children}</body>
    </html>
  );
}
TSX

# صفحة رئيسية بسيطة لو الصفحة مش موجودة
if [ ! -f "$WEB/src/app/page.tsx" ]; then
  cat > "$WEB/src/app/page.tsx" <<'TSX'
export default function Home() {
  return (
    <main className="max-w-5xl mx-auto p-6">
      <h1 className="text-3xl font-bold">Aqario</h1>
      <p className="text-gray-600 mt-2">المنصة جاهزة ✨</p>
    </main>
  );
}
TSX
fi

# -------- 2) إزالة تضارب app/pages --------
[ -d "$WEB/src/pages" ] && rm -rf "$WEB/src/pages"

# -------- 3) ضبط next.config + tailwind + postcss --------
cat > "$WEB/next.config.mjs" <<'JS'
/** @type {import('next').NextConfig} */
const nextConfig = { reactStrictMode: true };
export default nextConfig;
JS

cat > "$WEB/tailwind.config.js" <<'JS'
/** @type {import('tailwindcss').Config} */
module.exports = {
  content: ["./src/**/*.{ts,tsx}"],
  theme: { extend: {} },
  plugins: [],
};
JS

cat > "$WEB/postcss.config.js" <<'JS'
module.exports = {
  plugins: {
    tailwindcss: {},
    autoprefixer: {},
  },
};
JS

# -------- 4) إجبار ResponsiveSearch على وضع العميل لو موجود --------
RS="$WEB/src/components/ResponsiveSearch.tsx"
if [ -f "$RS" ]; then
  if ! head -n1 "$RS" | grep -q "use client"; then
    sed -i "1i'use client';" "$RS"
  fi
fi

# -------- 5) تثبيت تبعيات الويب الضرورية --------
echo "[*] Installing web deps…"
( cd "$WEB" && HUSKY=0 npm i tailwindcss postcss autoprefixer -D >/dev/null 2>&1 || true )
# SWC مناسب لـ ARM (UserLAnd على أندرويد)
ARCH="$(uname -m || true)"
if [[ "$ARCH" == "aarch64" || "$ARCH" == "arm64" ]]; then
  ( cd "$WEB" && npm i -D @next/swc-linux-arm64-gnu@14.2.31 >/dev/null 2>&1 || true )
fi
# تأكد أن سكربت dev يستجيب لمتغير PORT
if [ -f "$WEB/package.json" ]; then
  sed -i 's#"dev": *"next dev[^"]*"#"dev": "next dev -p ${PORT:-3000}"#' "$WEB/package.json" || true
fi

# -------- 6) تثبيت تبعيات API + WEB (لو ناقصة) --------
echo "[*] npm install (root workspaces)…"
( cd "$ROOT" && HUSKY=0 npm i >/dev/null 2>&1 || true )
echo "[*] npm install (api)…"
( cd "$API"  && HUSKY=0 npm i >/dev/null 2>&1 || true )
echo "[*] npm install (web)…"
( cd "$WEB"  && HUSKY=0 npm i >/dev/null 2>&1 || true )

# -------- 7) تشغيل الخوادم معاً --------
# قتل أي بروسس قديمة على 4000/3000
if command -v fuser >/dev/null 2>&1; then
  fuser -k 4000/tcp 2>/dev/null || true
  fuser -k 3000/tcp 2>/dev/null || true
fi

API_PORT="${API_PORT:-4000}"
WEB_PORT="${WEB_PORT:-3000}"
export NEXT_PUBLIC_API_URL="${NEXT_PUBLIC_API_URL:-http://localhost:${API_PORT}}"

echo "-------------------------------------------"
echo "API:  http://localhost:${API_PORT}"
echo "WEB:  http://localhost:${WEB_PORT}"
echo "Stop: Ctrl+C"
echo "-------------------------------------------"

( cd "$API" && PORT="$API_PORT" npm run dev ) & API_PID=$!
sleep 2
( cd "$WEB" && HOST=0.0.0.0 PORT="$WEB_PORT" npm run dev ) & WEB_PID=$!

trap 'echo; echo "[*] stopping…"; kill $API_PID $WEB_PID 2>/dev/null || true' INT TERM
wait

#!/usr/bin/env bash
set -euo pipefail

WEB="apps/web"
LAY="$WEB/src/app/layout.tsx"

# 1) تأكد من وجود مجلد app وملف CSS
mkdir -p "$WEB/src/app"
if [ ! -f "$WEB/src/app/globals.css" ]; then
  cat > "$WEB/src/app/globals.css" <<'CSS'
@tailwind base;
@tailwind components;
@tailwind utilities;
CSS
fi

# 2) patch: غيّر أي استيراد لـ "@/styles/globals.css" إلى "./globals.css"
if [ -f "$LAY" ]; then
  sed -i "s#['\"]@/styles/globals.css['\"]#\"./globals.css\"#g" "$LAY" || true
else
  # لو layout.tsx مش موجود، نعمل واحد بسيط
  cat > "$LAY" <<'TSX'
export const metadata = { title: "Aqario" };
import "./globals.css";
export default function RootLayout({children}:{children:React.ReactNode}) {
  return <html lang="en"><body className="min-h-screen">{children}</body></html>;
}
TSX
fi

# 3) حل تضارب app/pages: لو فيه src/pages احذفيه
if [ -d "$WEB/src/app" ] && [ -d "$WEB/src/pages" ]; then
  rm -rf "$WEB/src/pages"
fi

# 4) next.config.mjs بدون experimental.appDir
cat > "$WEB/next.config.mjs" <<'JS'
/** @type {import('next').NextConfig} */
const nextConfig = { reactStrictMode: true };
export default nextConfig;
JS

# 5) ثبتي تبعيات web لو طلب SWC/React Types
( cd "$WEB" && HUSKY=0 npm i )

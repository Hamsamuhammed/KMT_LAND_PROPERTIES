#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd -P)"
WEB="$ROOT/apps/web"
API="$ROOT/services/api"
API_PORT="${API_PORT:-4000}"
WEB_PORT="${WEB_PORT:-3000}"

say(){ printf "\033[1;32m[*]\033[0m %s\n" "$*"; }
warn(){ printf "\033[1;33m[!]\033[0m %s\n" "$*"; }
err(){ printf "\033[1;31m[✘]\033[0m %s\n" "$*"; }

say "Root: $ROOT"

# 0) أفل أي بورتات/عمليات قديمة
kill_port(){ local p="$1";
  if command -v fuser >/dev/null 2>&1; then fuser -k "${p}/tcp" 2>/dev/null || true
  elif command -v lsof >/dev/null 2>&1; then kill -9 "$(lsof -ti tcp:$p)" 2>/dev/null || true
  fi
}
say "Stopping on :$API_PORT and :$WEB_PORT (if any)…"
kill_port "$API_PORT"; kill_port "$WEB_PORT"
pkill -f "ts-node-dev" 2>/dev/null || true
pkill -f "next dev"    2>/dev/null || true

# 1) فكّ أي تداخل Aqario/Aqario
if [ -d "$ROOT/Aqario" ]; then
  say "Flattening nested ./Aqario/…"
  shopt -s dotglob nullglob
  for p in "$ROOT/Aqario"/*; do
    [ -e "$ROOT/$(basename "$p")" ] || mv "$p" "$ROOT/"
  done
  rmdir "$ROOT/Aqario" 2>/dev/null || true
fi

# 2) ثبتي هيكل المجلدات
mkdir -p "$WEB/src/app" "$WEB/src/components/ui" "$WEB/src/lib" "$API/src/routes"

# 3) باك آب بسيط قبل التعديل
TS="$(date +%Y%m%d-%H%M%S)"
mkdir -p "$ROOT/.backup/$TS"
tar -cf "$ROOT/.backup/$TS/web.tar" -C "$ROOT" apps/web 2>/dev/null || true

# 4) نظّف تعارض App Router / Pages Router
[ -d "$WEB/src/pages" ] && { say "Removing src/pages (conflict)"; rm -rf "$WEB/src/pages"; }

# 5) ثبتي ملفات Next الأساسية (هتتكتب حتى لو موجود القديم)
cat > "$WEB/src/app/globals.css" <<'CSS'
@tailwind base;
@tailwind components;
@tailwind utilities;
CSS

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

# صفحة رئيسية بسيطة (لو عندك page.tsx قديم سيبناه)
if [ ! -f "$WEB/src/app/page.tsx" ]; then
cat > "$WEB/src/app/page.tsx" <<'TSX'
import { fetchProperties } from "@/lib/data";
import Card from "@/components/ui/Card";
import Button from "@/components/ui/Button";
import Badge from "@/components/ui/Badge";

export default async function Page() {
  const items = await fetchProperties().catch(() => []);
  return (
    <main className="max-w-5xl mx-auto p-6 space-y-6">
      <h1 className="text-3xl font-bold">Aqario</h1>
      <div className="grid gap-4 md:grid-cols-2">
        {items.map((p:any) => (
          <Card key={p.id}>
            <div className="text-lg font-semibold">{p.title}</div>
            <div className="text-gray-600">{p.location}</div>
            <div className="mt-2"><Badge>{p.price?.toLocaleString?.() || p.price} ج.م</Badge></div>
          </Card>
        ))}
      </div>
      <Button onClick={() => location.reload()}>تحديث</Button>
    </main>
  );
}
TSX
fi

# 6) صحّحي أي import قديم لـ "@/styles/globals.css"
grep -RIl "@/styles/globals.css" "$WEB/src" 2>/dev/null \
  | xargs -r sed -i 's#@/styles/globals.css#@/app/globals.css#g'

# 7) UI Components (لو ناقصة)
[ -f "$WEB/src/components/ui/Button.tsx" ] || cat > "$WEB/src/components/ui/Button.tsx" <<'TSX'
'use client';
import * as React from 'react';
type Props = React.ButtonHTMLAttributes<HTMLButtonElement> & { variant?: 'primary'|'ghost' };
export default function Button({ variant='primary', className='', ...rest }: Props) {
  const base = 'px-4 py-2 rounded-md text-sm font-medium transition';
  const styles = variant==='ghost' ? 'bg-transparent hover:bg-gray-100' : 'bg-black text-white hover:opacity-90';
  return <button className={`${base} ${styles} ${className}`} {...rest} />;
}
TSX

[ -f "$WEB/src/components/ui/Card.tsx" ] || cat > "$WEB/src/components/ui/Card.tsx" <<'TSX'
import * as React from 'react';
export default function Card({ className='', children }:{className?:string; children:React.ReactNode}) {
  return <div className={`rounded-xl border border-gray-200 p-4 shadow-sm ${className}`}>{children}</div>;
}
TSX

[ -f "$WEB/src/components/ui/Badge.tsx" ] || cat > "$WEB/src/components/ui/Badge.tsx" <<'TSX'
import * as React from 'react';
export default function Badge({children}:{children:React.ReactNode}) {
  return <span className="inline-block rounded-full bg-gray-100 px-2 py-1 text-xs text-gray-700">{children}</span>;
}
TSX

# 8) lib/data.ts (يحلو مشكلة "@/src/lib/data")
cat > "$WEB/src/lib/data.ts" <<'TS'
export type Property = { id:string; title:string; location:string; price:number; image?:string };

export function getApiBase() {
  return process.env.NEXT_PUBLIC_API_URL || 'http://localhost:4000';
}

export async function fetchProperties(): Promise<Property[]> {
  const base = getApiBase();
  const res = await fetch(`${base}/api/properties`, { headers: { 'content-type': 'application/json' } });
  if (!res.ok) throw new Error('HTTP ' + res.status);
  return res.json() as Promise<Property[]>;
}
TS

# 9) next.config.mjs نظيف (من غير experimental.appDir)
cat > "$WEB/next.config.mjs" <<'JS'
/** @type {import('next').NextConfig} */
const nextConfig = { reactStrictMode: true };
export default nextConfig;
JS

# 10) Tailwind + PostCSS (استخدام @tailwindcss/postcss)
cat > "$WEB/postcss.config.js" <<'JS'
module.exports = {
  plugins: {
    "@tailwindcss/postcss": {},
    autoprefixer: {},
  },
};
JS

cat > "$WEB/tailwind.config.js" <<'JS'
/** @type {import('tailwindcss').Config} */
module.exports = {
  content: ["./src/**/*.{ts,tsx}"],
  theme: { extend: {} },
  plugins: [],
};
JS

# 11) tsconfig aliases (@/* و @/src/*)
if [ -f "$WEB/tsconfig.json" ]; then
  node - "$WEB/tsconfig.json" <<'NODE'
const fs=require('fs'); const p=process.argv[1];
const j=JSON.parse(fs.readFileSync(p,'utf8'));
j.compilerOptions ||= {};
j.compilerOptions.baseUrl ||= ".";
j.compilerOptions.paths ||= {};
j.compilerOptions.paths["@/*"]=["./src/*"];
j.compilerOptions.paths["@/src/*"]=["./src/*"];
fs.writeFileSync(p, JSON.stringify(j,null,2));
NODE
fi
# واستبدال أي "@/src/" إلى "@/"
grep -RIl "@/src/" "$WEB/src" 2>/dev/null | xargs -r sed -i 's#@/src/#@/#g'

# 12) سكربت dev في web يحترم PORT
if [ -f "$WEB/package.json" ]; then
  sed -i 's#"dev": *"next dev[^"]*"#"dev": "next dev -p ${PORT:-3000}"#' "$WEB/package.json" || true
fi

# 13) API بسيط (لو ناقص)
[ -f "$API/src/index.ts" ] || cat > "$API/src/index.ts" <<'TS'
import express from "express";
import cors from "cors";
const app = express();
app.use(cors());
app.use(express.json());

const properties = [
  { id:"1", title:"شقة فاخرة — القاهرة الجديدة", location:"التجمع الخامس"، price: 2450000 },
  { id:"2", title:"فيلا على البحر — الساحل", location:"قرية بيانكي"، price: 7800000 },
];

app.get("/api/properties", (_req, res) => res.json(properties));
const port = Number(process.env.PORT || 4000);
app.listen(port, () => console.log("API running on http://localhost:"+port));
TS

# 14) package.json للـ API (لو ناقص)
[ -f "$API/package.json" ] || cat > "$API/package.json" <<'JSON'
{
  "name": "aqario-api",
  "version": "1.0.0",
  "type": "commonjs",
  "scripts": {
    "dev": "ts-node-dev --respawn --transpile-only src/index.ts",
    "build": "tsc",
    "start": "node dist/index.js"
  },
  "dependencies": {
    "cors": "^2.8.5",
    "express": "^4.19.2"
  },
  "devDependencies": {
    "ts-node-dev": "^2.0.0",
    "typescript": "^5.4.5",
    "@types/node": "^20.12.7",
    "@types/express": "^4.17.21",
    "@types/cors": "^2.8.17"
  }
}
JSON

# 15) تثبيت تبعيات (مختصر)
say "Installing dependencies (root/api/web)…"
( cd "$ROOT" && HUSKY=0 npm i >/dev/null 2>&1 || true )
( cd "$API"  && HUSKY=0 npm i >/dev/null 2>&1 || true )
( cd "$WEB"  && HUSKY=0 npm i -D @tailwindcss/postcss autoprefixer >/dev/null 2>&1 || true )

# SWC لـ ARM إن لزم
ARCH="$(uname -m || true)"
if [[ "$ARCH" == "aarch64" || "$ARCH" == "arm64" ]]; then
  ( cd "$WEB" && npm i -D @next/swc-linux-arm64-gnu@14.2.31 >/dev/null 2>&1 || true )
fi

# 16) شغّل الخدمتين
export NEXT_PUBLIC_API_URL="${NEXT_PUBLIC_API_URL:-http://localhost:${API_PORT}}"
say "Starting API :$API_PORT and Web :$WEB_PORT …"
( cd "$API" && PORT="$API_PORT" npm run dev ) & API_PID=$!
sleep 2
( cd "$WEB" && HOST=0.0.0.0 PORT="$WEB_PORT" npm run dev ) & WEB_PID=$!

echo "-------------------------------------------"
echo "API:  http://localhost:$API_PORT"
echo "WEB:  http://localhost:$WEB_PORT"
echo "Stop: Ctrl+C"
echo "-------------------------------------------"

trap 'echo; say "Stopping…"; kill $API_PID $WEB_PID 2>/dev/null || true' INT TERM
wait

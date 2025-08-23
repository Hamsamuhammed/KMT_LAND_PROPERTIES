#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
API="$ROOT/services/api"
WEB="$ROOT/services/web"

say(){ printf "\033[1;32m[*]\033[0m %s\n" "$*"; }
warn(){ printf "\033[1;33m[!]\033[0m %s\n" "$*"; }

say "🔁 Rebrand repo → Aqario + auto-fixes"

# 1) تأكيد وجود الشجرة الأساسية
mkdir -p "$API/src/server" "$API/src/routes" "$WEB/src/app" "$WEB/src/lib" "$WEB/src/components/ui"

# 2) package.json للـ API
if [ ! -f "$API/package.json" ]; then
  cat > "$API/package.json" <<'PJSON'
{
  "name": "aqario-api",
  "version": "1.0.0",
  "type": "module",
  "scripts": {
    "dev": "tsx watch src/server/index.ts",
    "build": "tsc -p tsconfig.json",
    "start": "node dist/server/index.js"
  },
  "dependencies": {
    "cors": "^2.8.5",
    "express": "^4.19.2",
    "helmet": "^7.1.0"
  },
  "devDependencies": {
    "tsx": "^4.19.2",
    "typescript": "^5.5.4"
  }
}
PJSON
fi

# tsconfig API
cat > "$API/tsconfig.json" <<'TS'
{
  "compilerOptions": {
    "target": "ES2020",
    "module": "ESNext",
    "moduleResolution": "Node",
    "rootDir": "src",
    "outDir": "dist",
    "esModuleInterop": true,
    "skipLibCheck": true,
    "strict": false
  },
  "include": ["src"]
}
TS

# index.ts + route صحّي
cat > "$API/src/server/index.ts" <<'TS'
import express from "express";
import cors from "cors";
import helmet from "helmet";
import properties from "../routes/properties.js";

const app = express();
app.use(cors());
app.use(helmet());
app.use(express.json());

app.get("/api/health", (_req, res) => res.json({ ok: true, service: "api" }));
app.use("/api/properties", properties);

const PORT = process.env.PORT || 4000;
app.listen(PORT, () => {
  console.log(`[API] http://localhost:${PORT}`);
});
TS

cat > "$API/src/routes/properties.ts" <<'TS'
import { Router } from "express";
const r = Router();
r.get("/", (_req, res) => {
  res.json([
    { id: 1, title: "Modern Apartment", price: 2500000, location: "New Cairo" },
    { id: 2, title: "Villa with Garden", price: 8000000, location: "Sheikh Zayed" }
  ]);
});
export default r;
TS

# 3) Web package.json و tsconfig و next.config و صفحات
if [ ! -f "$WEB/package.json" ]; then
  cat > "$WEB/package.json" <<'PJSON'
{
  "name": "aqario-web",
  "version": "1.0.0",
  "private": true,
  "type": "module",
  "scripts": {
    "dev": "next dev -p ${PORT:-3000}",
    "build": "next build",
    "start": "next start -p ${PORT:-3000}"
  },
  "dependencies": {
    "next": "14.2.5",
    "react": "18.3.1",
    "react-dom": "18.3.1"
  },
  "devDependencies": {
    "typescript": "^5.5.4",
    "@types/node": "^20.14.10",
    "@types/react": "^18.3.3"
  }
}
PJSON
fi

cat > "$WEB/tsconfig.json" <<'TS'
{
  "compilerOptions": {
    "target": "ES2020",
    "jsx": "react-jsx",
    "module": "ESNext",
    "moduleResolution": "Node",
    "baseUrl": "src",
    "paths": { "@/*": ["*"] },
    "esModuleInterop": true,
    "skipLibCheck": true
  },
  "include": ["src", ".next/types/**/*.ts"]
}
TS

# next.config مع rewrite للـAPI
cat > "$WEB/next.config.js" <<'JS'
/** @type {import('next').NextConfig} */
const API = process.env.NEXT_PUBLIC_API_URL || "http://localhost:4000/api";
export default {
  async rewrites() {
    return [{ source: "/api/:path*", destination: `${API}/:path*` }];
  }
};
JS

# root layout + CSS
mkdir -p "$WEB/src/app"
cat > "$WEB/src/app/layout.tsx" <<'TSX'
export const metadata = { title: "Aqario", description: "AI-powered real estate hub" };
export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en"><body style={{background:"#0f172a",color:"#e2e8f0",fontFamily:"Inter, system-ui, sans-serif"}}>{children}</body></html>
  );
}
TSX

cat > "$WEB/src/app/globals.css" <<'CSS'
*{box-sizing:border-box}html,body{margin:0;padding:0}
.container{max-width:980px;margin:0 auto;padding:24px}
.h1{font-size:46px;font-weight:800;letter-spacing:.5px}
.card{border:1px solid #1f2937;background:#0b1220;padding:16px;border-radius:16px}
.badge{display:inline-block;background:#111827;color:#d1d5db;padding:6px 10px;border-radius:10px}
.btn{background:#2563eb;color:#fff;border:none;border-radius:12px;padding:12px 18px;font-weight:600}
.btn:hover{opacity:.9}
CSS

# صفحة ترحيب + فحص الصحة
cat > "$WEB/src/app/page.tsx" <<'TSX'
"use client";
import { useEffect, useState } from "react";

export default function Home() {
  const [health, setHealth] = useState("Checking…");
  useEffect(() => {
    fetch("/api/health").then(r => r.ok ? r.json() : Promise.reject()).then(_ => setHealth("OK ✅")).catch(_ => setHealth("Down ❌"));
  }, []);
  return (
    <main className="container">
      <h1 className="h1">Welcome to Aqario 🌍</h1>
      <p style={{maxWidth:680, lineHeight:1.6}}>Your AI-powered hub for smarter real estate. Explore properties and close deals faster.</p>
      <div style={{marginTop:16, marginBottom:12}}>
        <a className="btn" href="#">🚀 Explore Now</a>
      </div>
      <span className="badge">API health: {health}</span>
    </main>
  );
}
TSX

# lib/data (احتياطي)
cat > "$WEB/src/lib/data.ts" <<'TS'
export async function fetchProperties(){
  const r = await fetch("/api/properties");
  if(!r.ok) return [];
  return r.json();
}
TS

# 4) شوية استبدالات rebrand في كامل المشروع
if command -v rg >/dev/null 2>&1; then FINDER="rg -l"; else FINDER="grep -RIl"; fi
$FINDER "Aqario\|Aqario" "$ROOT" 2>/dev/null | while read -r f; do
  sed -i 's/Aqario/Aqario/g;s/Aqario/Aqario/g' "$f" || true
done

# 5) تثبيت الاعتمادات الأساسية
say "📦 Installing deps (API + Web)"
( cd "$API" && npm i )
( cd "$WEB" && npm i )

say "✅ Rebrand & scaffolding done"

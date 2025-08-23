#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd -P)"
API_DIR="$ROOT/services/api"
WEB_DIR="$ROOT/services/web"
API_PORT="${API_PORT:-4000}"
WEB_PORT="${WEB_PORT:-3000}"

say(){ printf "\033[1;32m[*]\033[0m %s\n" "$*"; }
warn(){ printf "\033[1;33m[!]\033[0m %s\n" "$*"; }

say "Root: $ROOT"
mkdir -p "$API_DIR/src/server" "$API_DIR/src/routes"
mkdir -p "$WEB_DIR/src/app" "$WEB_DIR/src/lib" "$WEB_DIR/src/components/ui"

############################################
# API — package.json + tsconfig + source
############################################
cat > "$API_DIR/package.json" <<'JSON'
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
JSON

cat > "$API_DIR/tsconfig.json" <<'JSON'
{
  "compilerOptions": {
    "target": "ES2020",
    "module": "ESNext",
    "moduleResolution": "Node",
    "rootDir": "src",
    "outDir": "dist",
    "esModuleInterop": true,
    "strict": false,
    "skipLibCheck": true
  },
  "include": ["src"]
}
JSON

cat > "$API_DIR/src/routes/properties.ts" <<'TS'
import { Router } from "express";
const router = Router();

const items = [
  { id: 1, title: "Modern Apartment", price: 2500000, location: "New Cairo" },
  { id: 2, title: "Villa with Garden", price: 8000000, location: "Sheikh Zayed" }
];

router.get("/", (_req, res) => res.json(items));

export default router;
TS

cat > "$API_DIR/src/server/index.ts" <<'TS'
import express from "express";
import cors from "cors";
import helmet from "helmet";
import properties from "../routes/properties.js";

const app = express();
app.use(cors());
app.use(helmet());
app.use(express.json());

// health
app.get("/api/health", (_req, res) => res.json({ ok: true, service: "api" }));

// properties
app.use("/api/properties", properties);

const PORT = Number(process.env.PORT || 4000);
app.listen(PORT, () => console.log(`[API] http://localhost:${PORT}`));
TS

############################################
# WEB — package.json + tsconfig + next + src
############################################
cat > "$WEB_DIR/package.json" <<'JSON'
{
  "name": "aqario-web",
  "version": "1.0.0",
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
  }
}
JSON

cat > "$WEB_DIR/tsconfig.json" <<'JSON'
{
  "compilerOptions": {
    "target": "ES2020",
    "lib": ["dom", "dom.iterable", "esnext"],
    "allowJs": false,
    "skipLibCheck": true,
    "strict": false,
    "noEmit": true,
    "module": "esnext",
    "moduleResolution": "bundler",
    "resolveJsonModule": true,
    "isolatedModules": true,
    "jsx": "preserve",
    "baseUrl": ".",
    "paths": {
      "@/*": ["src/*"]
    }
  },
  "include": ["next-env.d.ts", "src/**/*"],
  "exclude": ["node_modules"]
}
JSON

cat > "$WEB_DIR/next.config.mjs" <<'JS'
/** @type {import('next').NextConfig} */
const nextConfig = { reactStrictMode: true };
export default nextConfig;
JS

# app/layout + globals
cat > "$WEB_DIR/src/app/globals.css" <<'CSS'
:root{--bg:#0b1220;--fg:#e8eefc;--muted:#9fb1d6;--accent:#66e0a3}
*{box-sizing:border-box}
html,body{padding:0;margin:0;height:100%}
body{background:var(--bg);color:var(--fg);font-family:ui-sans-serif,system-ui,Segoe UI,Roboto,Ubuntu}
a{color:inherit;text-decoration:none}
.container{max-width:1100px;margin:0 auto;padding:24px}
.hero{padding:48px 0}
.btn{display:inline-flex;gap:8px;align-items:center;border:0;border-radius:10px;background:#2563eb;color:#fff;padding:10px 16px;cursor:pointer}
.card{background:#0f172a;border:1px solid #1f2a44;border-radius:16px;padding:16px}
.grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(260px,1fr));gap:16px}
.badge{display:inline-block;background:#1f2a44;border-radius:999px;color:#cbd5e1;padding:4px 10px;font-size:12px}
.footer{opacity:.7;margin-top:40px}
CSS

cat > "$WEB_DIR/src/app/layout.tsx" <<'TSX'
import "./globals.css";
import type { Metadata } from "next";

export const metadata: Metadata = {
  title: "Aqario",
  description: "AI-powered real estate hub"
};

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en" dir="ltr">
      <body>{children}</body>
    </html>
  );
}
TSX

# Welcome page
cat > "$WEB_DIR/src/app/page.tsx" <<'TSX'
"use client";
import { useEffect, useState } from "react";
import { fetchProperties } from "@/lib/data";

type P = { id:number; title:string; price:number; location:string };

export default function Page() {
  const [items,setItems]=useState<P[]>([]);
  const [ok,setOk]=useState<boolean>(false);

  useEffect(()=>{
    fetch("/api/health", { cache: "no-store" })
      .then(r=>setOk(r.ok))
      .catch(()=>setOk(false));
    fetchProperties().then(setItems).catch(()=>setItems([]));
  },[]);

  return (
    <main className="container">
      <section className="hero">
        <h1 style={{fontSize:32,margin:0}}>Welcome to Aqario 🌍</h1>
        <p style={{color:"var(--muted)"}}>
          Your AI-powered hub for smarter real estate. Explore properties and close deals faster.
        </p>
        <button className="btn" onClick={()=>location.reload()}>
          <span>🚀</span> Explore Now
        </button>
        <div style={{marginTop:12}}>
          <span className="badge">API health: {ok ? "OK" : "Checking…"}</span>
        </div>
      </section>

      <section className="grid">
        {items.map(p=>(
          <div key={p.id} className="card">
            <div style={{fontWeight:700}}>{p.title}</div>
            <div style={{color:"var(--muted)"}}>{p.location}</div>
            <div style={{marginTop:6,color:"var(--accent)"}}>{p.price.toLocaleString()} EGP</div>
          </div>
        ))}
      </section>

      <p className="footer">© {new Date().getFullYear()} Aqario — All rights reserved.</p>
    </main>
  );
}
TSX

# lib/data.ts
cat > "$WEB_DIR/src/lib/data.ts" <<'TS'
export async function fetchProperties(){
  const base = process.env.NEXT_PUBLIC_API_URL || "http://localhost:4000/api";
  try{
    const r = await fetch(`${base}/properties`, { cache: "no-store" });
    if(!r.ok) throw new Error(String(r.status));
    return await r.json();
  }catch(e){
    console.error("fetchProperties:", e);
    return [];
  }
}
TS

# UI (بسيط بدون Tailwind)
cat > "$WEB_DIR/src/components/ui/Button.tsx" <<'TSX'
export default function Button({children,onClick}:{children:React.ReactNode;onClick?:()=>void}){
  return <button onClick={onClick} className="btn">{children}</button>;
}
TSX
cat > "$WEB_DIR/src/components/ui/Card.tsx" <<'TSX'
export default function Card({children}:{children:React.ReactNode}){
  return <div className="card">{children}</div>;
}
TSX
cat > "$WEB_DIR/src/components/ui/Badge.tsx" <<'TSX'
export default function Badge({children}:{children:React.ReactNode}){
  return <span className="badge">{children}</span>;
}
TSX

# .env.local
echo "NEXT_PUBLIC_API_URL=http://localhost:${API_PORT}/api" > "$WEB_DIR/.env.local"

############################################
# Install deps if missing
############################################
say "Installing API deps…"
( cd "$API_DIR" && npm i )

say "Installing Web deps…"
( cd "$WEB_DIR" && npm i )

############################################
# Starter scripts
############################################
mkdir -p "$ROOT/scripts"

# start-all.sh (concurrently إن وجد)
cat > "$ROOT/scripts/start-all.sh" <<'BASH'
#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd -P)"
API="$ROOT/services/api"
WEB="$ROOT/services/web"
API_PORT="${API_PORT:-4000}"
WEB_PORT="${WEB_PORT:-3000}"
say(){ printf "\033[1;32m[*]\033[0m %s\n" "$*"; }
say "🚀 Starting Aqario (API:$API_PORT Web:$WEB_PORT)"
pkill -f "next dev" 2>/dev/null || true
pkill -f "tsx watch" 2>/dev/null || true
API_CMD="cd \"$API\" && PORT=\"$API_PORT\" npm run dev"
WEB_CMD="cd \"$WEB\" && PORT=\"$WEB_PORT\" npm run dev"
if command -v npx >/dev/null 2>&1 && npx --yes concurrently -v >/dev/null 2>&1; then
  npx --yes concurrently --names "API,WEB" --prefix-colors "blue,magenta" "$API_CMD" "$WEB_CMD"
else
  bash -lc "$API_CMD" & API_PID=$!
  sleep 2
  bash -lc "$WEB_CMD" & WEB_PID=$!
  trap 'kill ${API_PID:-0} ${WEB_PID:-0} 2>/dev/null || true' INT TERM
  wait
fi
BASH
chmod +x "$ROOT/scripts/start-all.sh"

# pm2-start.sh (بدون --prefix)
cat > "$ROOT/scripts/pm2-start.sh" <<'BASH'
#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd -P)"
API="$ROOT/services/api"
WEB="$ROOT/services/web"
API_PORT="${API_PORT:-4000}"
WEB_PORT="${WEB_PORT:-3000}"
npm -g ls pm2 >/dev/null 2>&1 || npm i -g pm2
pm2 start npm --name aqario-api --cwd "$API" -- run dev -- --port "$API_PORT" || pm2 start "npm run dev" --name aqario-api --cwd "$API"
pm2 start npm --name aqario-web --cwd "$WEB" -- run dev -- --port "$WEB_PORT" || pm2 start "npm run dev" --name aqario-web --cwd "$WEB"
pm2 save
echo
echo "PM2 running. Useful:"
echo "  pm2 logs"
echo "  pm2 status"
echo "  pm2 restart aqario-api aqario-web"
echo
BASH
chmod +x "$ROOT/scripts/pm2-start.sh"

say "✅ Done. Next steps:"
echo "1) تشغيل التطوير:  ./scripts/start-all.sh"
echo "2) أو إدارة بالخلفية (PM2):  ./scripts/pm2-start.sh"
echo "Web  : http://localhost:${WEB_PORT}"
echo "API  : http://localhost:${API_PORT}/api/health"

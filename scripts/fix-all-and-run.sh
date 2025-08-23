#!/usr/bin/env bash
set -euo pipefail

### ========= Helper Utils =========
say(){ printf "\033[1;32m[*]\033[0m %s\n" "$*"; }
warn(){ printf "\033[1;33m[!]\033[0m %s\n" "$*"; }
err(){ printf "\033[1;31m[x]\033[0m %s\n" "$*" >&2; }
ts(){ date +"%Y%m%d-%H%M%S"; }
backup_if_exists(){ local f="$1"; [ -f "$f" ] && cp -f "$f" "$f.bak.$(ts)"; }
ensure_dir(){ mkdir -p "$1"; }
close_port(){ local p="${1:-}"; [ -z "$p" ] && return 0; (command -v fuser >/dev/null && fuser -k "${p}/tcp" 2>/dev/null) || (command -v lsof >/dev/null && kill -9 "$(lsof -ti tcp:$p)" 2>/dev/null) || true; }

write_file(){ # write_file <path> <<'EOF' ... EOF
  local path="$1"; ensure_dir "$(dirname "$path")"; backup_if_exists "$path"; cat > "$path";
}

append_line_once(){ local path="$1"; local line="$2"; ensure_dir "$(dirname "$path")"; touch "$path"; grep -qxF "$line" "$path" || echo "$line" >> "$path"; }

### ========= Root & Structure =========
ROOT="$(cd "$(dirname "$0")/.." && pwd -P)"
API_DIR="$ROOT/services/api"
WEB_DIR="$ROOT/apps/web"
INFRA_DIR="$ROOT/infrastructure/docker"
DB_DIR="$ROOT/database"

API_PORT="${API_PORT:-4000}"
WEB_PORT="${WEB_PORT:-3000}"

say "Root: $ROOT"
ensure_dir "$ROOT"/{scripts,logs,tmp,public,"$API_DIR","$WEB_DIR","$INFRA_DIR/nginx","$DB_DIR"}

### ========= Environment Skeleton & .gitignore =========
append_line_once "$ROOT/.gitignore" "node_modules/"
append_line_once "$ROOT/.gitignore" ".next/"
append_line_once "$ROOT/.gitignore" "dist/"
append_line_once "$ROOT/.gitignore" ".env"
append_line_once "$ROOT/.gitignore" "logs/"
append_line_once "$ROOT/.gitignore" "tmp/"
[ -f "$ROOT/.env" ] || write_file "$ROOT/.env" <<'ENV'
# Global env (optional root scope)
ENV

### ========= Kill leftovers / Free ports =========
close_port "$API_PORT"; close_port "$WEB_PORT"
pkill -f "ts-node-dev" 2>/dev/null || true
pkill -f "tsx .*src" 2>/dev/null || true
pkill -f "next dev" 2>/dev/null || true

### ========= Sanity Checks =========
if command -v node >/dev/null; then
  NODEV="$(node -v | sed 's/^v//')"
  say "Node: v$NODEV"
else
  warn "Node غير مُثبت في PATH. السكربت سيتابع، لكن npm قد يفشل."
fi
if command -v npm >/dev/null; then
  NPMV="$(npm -v)"; say "npm: v$NPMV"
else
  warn "npm غير مُثبت."
fi

### ========= API Scaffolding (Express + TS + Security) =========
say "Scaffolding API…"
ensure_dir "$API_DIR/src"/{server,services,shared} "$API_DIR/data"

write_file "$API_DIR/package.json" <<'JSON'
{
  "name": "aqario-api",
  "version": "1.0.0",
  "type": "module",
  "private": true,
  "scripts": {
    "dev": "tsx watch src/server/index.ts",
    "build": "tsc -p tsconfig.json",
    "start": "node dist/server/index.js",
    "audit:fix": "npm audit fix || true",
    "dedupe": "npm dedupe || true",
    "check": "tsc -p tsconfig.json --noEmit"
  },
  "dependencies": {
    "compression": "^1.7.4",
    "cors": "^2.8.5",
    "dotenv": "^16.4.5",
    "express": "^4.19.2",
    "express-rate-limit": "^7.2.0",
    "helmet": "^7.1.0",
    "zod": "^3.23.8"
  },
  "devDependencies": {
    "tsx": "^4.16.2",
    "typescript": "^5.5.4"
  }
}
JSON

write_file "$API_DIR/tsconfig.json" <<'JSON'
{
  "compilerOptions": {
    "target": "ES2022",
    "module": "ES2022",
    "moduleResolution": "Bundler",
    "outDir": "dist",
    "rootDir": "src",
    "strict": true,
    "esModuleInterop": true,
    "resolveJsonModule": true,
    "skipLibCheck": true
  },
  "include": ["src"]
}
JSON

write_file "$API_DIR/.env.example" <<'ENV'
PORT=4000
CORS_ORIGIN=http://localhost:3000
RATE_WINDOW_MS=60000
RATE_MAX=300
ENV

write_file "$API_DIR/data/properties.json" <<'JSON'
[
  { "id":"p1", "title":"Apartment 120m New Cairo", "location":"New Cairo", "type":"apartment", "status":"sale", "price":3500000, "images":[], "description":"Cozy 2BR near services" },
  { "id":"p2", "title":"Villa 300m October", "location":"6th of October", "type":"villa", "status":"rent", "price":65000, "images":[], "description":"Standalone with garden" },
  { "id":"p3", "title":"Office 90m Maadi", "location":"Maadi", "type":"office", "status":"rent", "price":25000, "images":[], "description":"Ready to move" }
]
JSON

write_file "$API_DIR/src/shared/types.ts" <<'TS'
export type Property = {
  id: string;
  title: string;
  location?: string;
  type?: "apartment" | "villa" | "office" | "land";
  status?: "sale" | "rent";
  price?: number;
  images?: string[];
  description?: string;
};
export type LeadInput = {
  property_id: string;
  name: string;
  phone: string;
  note?: string;
  source?: string;
};
TS

write_file "$API_DIR/src/shared/schema.ts" <<'TS'
import { z } from "zod";
export const PropertyQuerySchema = z.object({
  q: z.string().optional(),
  type: z.enum(["apartment","villa","office","land"]).optional(),
  status: z.enum(["sale","rent"]).optional(),
  minPrice: z.coerce.number().optional(),
  maxPrice: z.coerce.number().optional()
});
export const LeadSchema = z.object({
  property_id: z.string().min(1),
  name: z.string().min(2),
  phone: z.string().min(5),
  note: z.string().optional(),
  source: z.string().optional()
});
TS

write_file "$API_DIR/src/services/property.ts" <<'TS'
import fs from "node:fs";
import path from "node:path";
import { Property } from "../shared/types.js";
import { PropertyQuerySchema } from "../shared/schema.js";
const dataPath = path.join(process.cwd(), "data", "properties.json");
export function listProperties(query: unknown): Property[] {
  const parsed = PropertyQuerySchema.parse(query);
  const all: Property[] = JSON.parse(fs.readFileSync(dataPath, "utf8"));
  return all.filter((p) => {
    if (parsed.q) {
      const q = parsed.q.toLowerCase();
      if (!(`${p.title} ${p.location} ${p.description}`.toLowerCase().includes(q))) return false;
    }
    if (parsed.type && p.type !== parsed.type) return false;
    if (parsed.status && p.status !== parsed.status) return false;
    if (parsed.minPrice && (p.price ?? 0) < parsed.minPrice) return false;
    if (parsed.maxPrice && (p.price ?? 0) > parsed.maxPrice) return false;
    return true;
  });
}
export function getProperty(id: string): Property | undefined {
  const all: Property[] = JSON.parse(fs.readFileSync(dataPath, "utf8"));
  return all.find(p => p.id === id);
}
TS

write_file "$API_DIR/src/server/routes.ts" <<'TS'
import { Router } from "express";
import { listProperties, getProperty } from "../services/property.js";
import { LeadSchema } from "../shared/schema.js";

const r = Router();

r.get("/health", (_req, res) => res.json({ ok: true }));

r.get("/properties", (req, res) => {
  const items = listProperties(req.query);
  res.json({ items, count: items.length });
});

r.get("/properties/:id", (req, res) => {
  const p = getProperty(req.params.id);
  if (!p) return res.status(404).json({ error: "Not found" });
  res.json(p);
});

r.post("/integrations/lead", (req, res) => {
  const parsed = LeadSchema.safeParse(req.body);
  if (!parsed.success) return res.status(400).json(parsed.error.format());
  // TODO: persist in real DB (here just log)
  console.log("[Lead]", parsed.data);
  res.json({ ok: true });
});

export default r;
TS

write_file "$API_DIR/src/server/index.ts" <<'TS'
import "dotenv/config";
import express from "express";
import cors from "cors";
import helmet from "helmet";
import compression from "compression";
import rateLimit from "express-rate-limit";
import routes from "./routes.js";

const app = express();
app.disable("x-powered-by");
app.use(express.json({ limit: "1mb" }));
app.use(helmet());
app.use(compression());

const origin = process.env.CORS_ORIGIN || "*";
app.use(cors({ origin }));

const limiter = rateLimit({
  windowMs: Number(process.env.RATE_WINDOW_MS || 60000),
  max: Number(process.env.RATE_MAX || 300)
});
app.use(limiter);

app.use("/api", routes);

const port = Number(process.env.PORT || 4000);
app.listen(port, () => {
  console.log(`[Aqario API] http://localhost:${port}/api/health`);
});
TS

### ========= Web Scaffolding (Next 14 + Tailwind + SEO + Security headers) =========
say "Scaffolding Web…"
ensure_dir "$WEB_DIR/src/app" "$WEB_DIR/src/components/ui" "$WEB_DIR/src/lib" "$WEB_DIR/public"

write_file "$WEB_DIR/package.json" <<'JSON'
{
  "name": "aqario-web",
  "private": true,
  "version": "1.0.0",
  "scripts": {
    "dev": "next dev -p 3000",
    "build": "next build",
    "start": "next start -p 3000"
  },
  "dependencies": {
    "classnames": "^2.5.1",
    "next": "14.2.5",
    "react": "18.3.1",
    "react-dom": "18.3.1",
    "zod": "^3.23.8"
  },
  "devDependencies": {
    "@types/node": "^20.14.9",
    "@types/react": "^18.3.3",
    "@types/react-dom": "^18.3.0",
    "autoprefixer": "^10.4.20",
    "postcss": "^8.4.41",
    "tailwindcss": "^3.4.10",
    "typescript": "^5.5.4"
  }
}
JSON

write_file "$WEB_DIR/tsconfig.json" <<'JSON'
{
  "compilerOptions": {
    "target": "ES2022",
    "lib": ["dom","es2022"],
    "jsx": "preserve",
    "module": "ESNext",
    "moduleResolution": "Bundler",
    "strict": true,
    "baseUrl": ".",
    "paths": { "@/*": ["./src/*"] },
    "resolveJsonModule": true,
    "noEmit": true
  },
  "include": ["next-env.d.ts","**/*.ts","**/*.tsx"],
  "exclude": ["node_modules"]
}
JSON

write_file "$WEB_DIR/postcss.config.js" <<'JS'
module.exports = { plugins: { tailwindcss: {}, autoprefixer: {} } };
JS

write_file "$WEB_DIR/tailwind.config.js" <<'JS'
/** @type {import('tailwindcss').Config} */
module.exports = {
  content: ["./src/**/*.{ts,tsx}"],
  theme: { extend: {} },
  plugins: []
};
JS

write_file "$WEB_DIR/next.config.mjs" <<'JS'
/** @type {import('next').NextConfig} */
const securityHeaders = [
  { key: "X-Frame-Options", value: "SAMEORIGIN" },
  { key: "X-Content-Type-Options", value: "nosniff" },
  { key: "Referrer-Policy", value: "strict-origin-when-cross-origin" }
  // ملاحظة: CSP صارم قد يقيّد التطوير؛ أضف عند الإنتاج.
];
const nextConfig = {
  async headers() {
    return [{ source: "/(.*)", headers: securityHeaders }];
  },
  images: { remotePatterns: [{ protocol: "https", hostname: "**" }] }
};
export default nextConfig;
JS

write_file "$WEB_DIR/.env.example" <<'ENV'
NEXT_PUBLIC_API_URL=http://localhost:4000/api
SITE_URL=http://localhost:3000
ENV

write_file "$WEB_DIR/src/app/globals.css" <<'CSS'
@tailwind base;
@tailwind components;
@tailwind utilities;
body { @apply bg-white text-gray-900; }
.container { @apply max-w-6xl mx-auto px-4; }
CSS

write_file "$WEB_DIR/src/app/layout.tsx" <<'TSX'
import "./globals.css";
import type { Metadata } from "next";
export const metadata: Metadata = {
  title: "Aqario – Your Smart Property Hub",
  description: "Search, filter, and connect with real estate opportunities.",
  alternates: { canonical: "/" }
};
export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="ar" dir="rtl">
      <body className="min-h-dvh">
        <header className="border-b">
          <div className="container py-3 flex items-center justify-between">
            <a href="/" className="font-bold">Aqario</a>
            <nav className="flex gap-4 text-sm">
              <a href="/properties">العقارات</a>
            </nav>
          </div>
        </header>
        <main className="container py-6">{children}</main>
        <footer className="border-t">
          <div className="container py-6 text-sm">© {new Date().getFullYear()} Aqario</div>
        </footer>
      </body>
    </html>
  );
}
TSX

# SEO: robots + sitemap
write_file "$WEB_DIR/src/app/robots.ts" <<'TS'
import type { MetadataRoute } from "next";
export default function robots(): MetadataRoute.Robots {
  const base = process.env.SITE_URL ?? "http://localhost:3000";
  return { rules: [{ userAgent: "*", allow: "/" }], sitemap: `${base}/sitemap.xml` };
}
TS

write_file "$WEB_DIR/src/app/sitemap.ts" <<'TS'
import type { MetadataRoute } from "next";
export default async function sitemap(): Promise<MetadataRoute.Sitemap> {
  const base = process.env.SITE_URL ?? "http://localhost:3000";
  return [
    { url: `${base}/`, changeFrequency: "daily", priority: 1.0 },
    { url: `${base}/properties`, changeFrequency: "daily", priority: 0.9 }
  ];
}
TS

# UI atoms
write_file "$WEB_DIR/src/components/ui/Button.tsx" <<'TSX'
'use client';
import * as React from 'react';
type Props = React.ButtonHTMLAttributes<HTMLButtonElement> & { variant?: 'primary'|'ghost' };
export default function Button({ variant='primary', className='', ...rest }: Props) {
  const base='px-4 py-2 rounded-md text-sm font-medium transition';
  const styles=variant==='ghost'?'bg-transparent hover:bg-gray-100':'bg-black text-white hover:opacity-90';
  return <button className={`${base} ${styles} ${className}`} {...rest} />;
}
TSX

write_file "$WEB_DIR/src/components/ui/Card.tsx" <<'TSX'
import * as React from 'react';
export default function Card({className='',children}:{className?:string;children:React.ReactNode}) {
  return <div className={`rounded-xl border border-gray-200 p-4 shadow-sm ${className}`}>{children}</div>;
}
TSX

write_file "$WEB_DIR/src/components/ui/Badge.tsx" <<'TSX'
import * as React from 'react';
export default function Badge({children}:{children:React.ReactNode}) {
  return <span className="inline-block rounded-full bg-gray-100 px-2 py-1 text-xs text-gray-700">{children}</span>;
}
TSX

# API helper
write_file "$WEB_DIR/src/lib/api.ts" <<'TS'
export const API_BASE = process.env.NEXT_PUBLIC_API_URL || "http://localhost:4000/api";
export async function getJSON<T>(url: string, params?: Record<string, any>): Promise<T> {
  const q = params ? "?" + new URLSearchParams(Object.entries(params).map(([k,v])=>[k,String(v)])).toString() : "";
  const res = await fetch(`${API_BASE}${url}${q}`, { headers: { "content-type":"application/json" }, cache: "no-store" });
  if (!res.ok) throw new Error(`HTTP ${res.status}`);
  return res.json() as Promise<T>;
}
TS

# Pages
write_file "$WEB_DIR/src/app/page.tsx" <<'TSX'
import Card from "@/src/components/ui/Card";
import Badge from "@/src/components/ui/Badge";
import { getJSON } from "@/src/lib/api";

export default async function Home() {
  const { items } = await getJSON<{items:any[]}>("/properties").catch(()=>({items:[]}));
  return (
    <div className="space-y-6">
      <h1 className="text-2xl font-bold">اكتشف أحدث العقارات</h1>
      <div className="grid gap-3 md:grid-cols-2">
        {items.map((it:any)=>(
          <Card key={it.id}>
            <div className="flex items-start justify-between">
              <div>
                <h3 className="font-bold">{it.title}</h3>
                <p className="text-sm text-gray-600">{it.location || "-"}</p>
                {it.price ? <p className="mt-1"><Badge>EGP {it.price}</Badge></p> : null}
              </div>
              <a href={`/properties/${it.id}`} className="text-blue-600 text-sm">تفاصيل</a>
            </div>
          </Card>
        ))}
      </div>
    </div>
  );
}
TSX

write_file "$WEB_DIR/src/app/properties/page.tsx" <<'TSX'
import { getJSON } from "@/src/lib/api";

export default async function PropertiesPage({ searchParams }: { searchParams: any }) {
  const { items, count } = await getJSON<{items:any[],count:number}>("/properties", searchParams).catch(()=>({items:[],count:0}));
  return (
    <div className="space-y-4">
      <h1 className="text-xl font-bold">نتائج البحث ({count})</h1>
      <div className="grid gap-2 md:grid-cols-5">
        <input name="q" placeholder="كلمة بحث" defaultValue={searchParams?.q||""} className="border rounded px-3 py-2" form="f"/>
        <input name="type" placeholder="apartment/villa/office/land" defaultValue={searchParams?.type||""} className="border rounded px-3 py-2" form="f"/>
        <input name="status" placeholder="sale/rent" defaultValue={searchParams?.status||""} className="border rounded px-3 py-2" form="f"/>
        <input name="minPrice" placeholder="minPrice" defaultValue={searchParams?.minPrice||""} className="border rounded px-3 py-2" form="f"/>
        <input name="maxPrice" placeholder="maxPrice" defaultValue={searchParams?.maxPrice||""} className="border rounded px-3 py-2" form="f"/>
        <button form="f" className="px-4 py-2 bg-black text-white rounded">فلتر</button>
        <form id="f" method="GET" action="/properties" />
      </div>
      <div className="grid gap-3 md:grid-cols-2">
        {items.map((it:any)=>(
          <div key={it.id} className="border rounded p-3">
            <div className="font-semibold">{it.title}</div>
            <div className="text-sm text-gray-600">{it.location}</div>
            {it.price ? <div className="mt-1">EGP {it.price}</div> : null}
            <a href={`/properties/${it.id}`} className="text-blue-600 text-sm">تفاصيل</a>
          </div>
        ))}
      </div>
    </div>
  );
}
TSX

write_file "$WEB_DIR/src/app/properties/[id]/page.tsx" <<'TSX'
import { API_BASE, getJSON } from "@/src/lib/api";
export default async function PropertyDetails({ params }: { params: { id: string } }) {
  const data = await getJSON<any>(`/properties/${params.id}`).catch(()=>null);
  if (!data) return <div>لم يتم العثور على العقار.</div>;
  return (
    <div className="space-y-3">
      <h1 className="text-2xl font-bold">{data.title}</h1>
      <p className="text-gray-600">{data.location}</p>
      <p>{data.description}</p>
      {data.price ? <p className="font-semibold">EGP {data.price}</p> : null}
      <form action={`${API_BASE.replace('/api','')}/api/integrations/lead`} method="post" className="space-y-2 border p-4 rounded">
        <input type="hidden" name="property_id" value={data.id} />
        <input name="name" placeholder="الاسم" className="border p-2 rounded w-full" />
        <input name="phone" placeholder="الهاتف" className="border p-2 rounded w-full" />
        <input name="note" placeholder="ملاحظة" className="border p-2 rounded w-full" />
        <button className="px-4 py-2 bg-black text-white rounded">إرسال Lead</button>
      </form>
    </div>
  );
}
TSX

### ========= Infrastructure (optional docker skeleton) =========
ensure_dir "$INFRA_DIR/nginx"
write_file "$INFRA_DIR/docker-compose.yml" <<'YML'
version: "3.9"
services:
  api:
    build: ../../services/api
    environment:
      - PORT=4000
      - CORS_ORIGIN=http://web:3000
    ports: [ "4000:4000" ]
  web:
    build: ../../apps/web
    environment:
      - NEXT_PUBLIC_API_URL=http://api:4000/api
      - SITE_URL=http://localhost:3000
    ports: [ "3000:3000" ]
  nginx:
    image: nginx:alpine
    volumes:
      - ./nginx/default.conf:/etc/nginx/conf.d/default.conf:ro
    ports: [ "80:80" ]
    depends_on: [ web, api ]
YML

write_file "$INFRA_DIR/nginx/default.conf" <<'NGX'
server {
  listen 80;
  server_name _;
  location /api/ { proxy_pass http://api:4000/api/; }
  location /     { proxy_pass http://web:3000/; }
}
NGX

### ========= Optional .env encryption helpers (manual) =========
if command -v openssl >/dev/null; then
  write_file "$ROOT/scripts/env-encrypt.sh" <<'BASH'
#!/usr/bin/env bash
set -euo pipefail
[ $# -lt 2 ] && { echo "Usage: $0 <.env path> <password-file>"; exit 1; }
openssl enc -aes-256-cbc -salt -in "$1" -out "$1.enc" -pass file:"$2"
echo "Encrypted to $1.enc"
BASH
  chmod +x "$ROOT/scripts/env-encrypt.sh"
  write_file "$ROOT/scripts/env-decrypt.sh" <<'BASH'
#!/usr/bin/env bash
set -euo pipefail
[ $# -lt 2 ] && { echo "Usage: $0 <.env.enc path> <password-file>"; exit 1; }
outfile="${1%.enc}"
openssl enc -d -aes-256-cbc -in "$1" -out "$outfile" -pass file:"$2"
echo "Decrypted to $outfile"
BASH
  chmod +x "$ROOT/scripts/env-decrypt.sh"
fi

### ========= Clean & Install & Quick Hardening =========
say "Deep clean…"
rm -rf "$ROOT/node_modules" "$API_DIR/node_modules" "$WEB_DIR/node_modules" "$WEB_DIR/.next" "$API_DIR/dist" 2>/dev/null || true
rm -f "$ROOT/package-lock.json" "$API_DIR/package-lock.json" "$WEB_DIR/package-lock.json" 2>/dev/null || true

say "Installing API deps…"
( cd "$API_DIR" && npm install && npm run dedupe && npm run audit:fix || true )

say "Installing Web deps…"
( cd "$WEB_DIR" && npm install || true )

### ========= Start (concurrently if available; else background) =========
say "Starting API + Web…"
export NEXT_PUBLIC_API_URL="http://localhost:${API_PORT}/api"
export SITE_URL="http://localhost:${WEB_PORT}"

if command -v npx >/dev/null && npx --yes concurrently -v >/dev/null 2>&1; then
  npx --yes concurrently \
    "cd '$API_DIR' && PORT='$API_PORT' npm run dev" \
    "cd '$WEB_DIR' && PORT='$WEB_PORT' npm run dev"
else
  ( cd "$API_DIR" && PORT="$API_PORT" npm run dev ) & API_PID=$!
  sleep 2
  ( cd "$WEB_DIR" && PORT="$WEB_PORT" npm run dev ) & WEB_PID=$!
  echo "-------------------------------------------"
  echo "API:  http://localhost:$API_PORT/api/health"
  echo "WEB:  http://localhost:$WEB_PORT"
  echo "Stop: Ctrl+C"
  echo "-------------------------------------------"
  trap 'echo; say "Stopping…"; kill ${API_PID:-0} ${WEB_PID:-0} 2>/dev/null || true' INT TERM
  wait
fi

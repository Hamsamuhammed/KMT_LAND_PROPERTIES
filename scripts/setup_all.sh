#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd -P)"
cd "$ROOT"

# ===== ألوان بسيطة =====
green(){ printf "\033[0;32m%s\033[0m\n" "$*"; }
yellow(){ printf "\033[1;33m%s\033[0m\n" "$*"; }
red(){ printf "\033[0;31m%s\033[0m\n" "$*"; }

# ===== مساعدات =====
ensure_dir(){ mkdir -p "$1"; }
ensure_file(){ [ -f "$1" ] || { ensure_dir "$(dirname "$1")"; printf "%s" "$2" > "$1"; }; }
crlf_fix(){ sed -i 's/\r$//' "$1" 2>/dev/null || true; }

PM="${PM:-npm}"              # لو عايزة yarn/pnpm اكتبيه PM=pnpm قبل الأمر
API_DIR="services/api"
WEB_DIR="apps/web"

green "▶ Project root: $ROOT"
ensure_dir "$API_DIR/src/routes"
ensure_dir "$WEB_DIR/src"

# ===== 0) معالجة بنية متداخلة Aqario/Aqario إن وُجدت =====
if [ -d "$ROOT/Aqario" ]; then
  yellow "• Flatten: نقل محتويات ./Aqario إلى الجذر…"
  shopt -s dotglob nullglob
  for p in "$ROOT"/Aqario/*; do
    name="$(basename "$p")"
    if [ -e "$ROOT/$name" ]; then
      yellow "  - تخطّي (موجود): $name"
    else
      mv "$p" "$ROOT/"
      green  "  + نقل: $name"
    fi
  done
  rmdir "$ROOT/Aqario" 2>/dev/null || true
fi

# ===== 1) ملفات الـ API =====
ensure_file "$API_DIR/package.json" "$(cat <<'JSON'
{
  "name": "aqario-api",
  "version": "1.0.0",
  "private": true,
  "type": "commonjs",
  "main": "dist/index.js",
  "scripts": {
    "dev": "ts-node-dev --respawn --transpile-only src/index.ts",
    "build": "tsc -p tsconfig.json",
    "start": "node dist/index.js",
    "typecheck": "tsc -p tsconfig.json --noEmit"
  },
  "dependencies": {
    "cors": "^2.8.5",
    "dotenv": "^16.4.5",
    "express": "^4.19.2"
  },
  "devDependencies": {
    "@types/cors": "^2.8.17",
    "@types/express": "^4.17.21",
    "@types/node": "^20.12.7",
    "ts-node-dev": "^2.0.0",
    "typescript": "^5.4.5"
  },
  "engines": { "node": ">=18" }
}
JSON
)"

ensure_file "$API_DIR/tsconfig.json" "$(cat <<'JSON'
{
  "compilerOptions": {
    "target": "ES2020",
    "module": "CommonJS",
    "rootDir": "src",
    "outDir": "dist",
    "strict": true,
    "esModuleInterop": true,
    "skipLibCheck": true
  },
  "include": ["src"]
}
JSON
)"

ensure_file "$API_DIR/.env" "PORT=4000\n"

ensure_file "$API_DIR/src/types.ts" "$(cat <<'TS'
export type Property = {
  id: string;
  title: string;
  location: string;
  price: number;
  image?: string;
};
TS
)"

ensure_file "$API_DIR/src/routes/properties.ts" "$(cat <<'TS'
import { Router } from "express";
import type { Property } from "../types";

const router = Router();

const data: Property[] = [
  { id: "1", title: "Apartment — Dokki", location: "Giza", price: 1500000, image: "" },
  { id: "2", title: "Villa — 6th October", location: "Giza", price: 6500000, image: "" },
  { id: "3", title: "Studio — Nasr City", location: "Cairo", price: 900000, image: "" }
];

router.get("/", (_req, res) => {
  res.json(data);
});

export default router;
TS
)"

ensure_file "$API_DIR/src/routes/users.ts" "$(cat <<'TS'
import { Router } from "express";
const router = Router();

router.get("/", (_req, res) => {
  res.json([{ id: "u1", name: "Admin" }]);
});

export default router;
TS
)"

ensure_file "$API_DIR/src/index.ts" "$(cat <<'TS'
import "dotenv/config";
import express from "express";
import cors from "cors";
import properties from "./routes/properties";
import users from "./routes/users";

const app = express();
app.use(cors());
app.use(express.json());

app.get("/", (_req, res) => res.json({ ok: true, service: "api" }));
app.use("/properties", properties);
app.use("/users", users);

const PORT = Number(process.env.PORT || 4000);
app.listen(PORT, () => {
  console.log(`API running on http://localhost:${PORT}`);
});
TS
)"

# ===== 2) ملفات الـ Web (Next + Tailwind) =====
ensure_file "$WEB_DIR/package.json" "$(cat <<'JSON'
{
  "name": "aqario-web",
  "version": "1.0.0",
  "private": true,
  "type": "module",
  "scripts": {
    "dev": "next dev -p ${PORT:-3000}",
    "build": "next build",
    "start": "next start -p ${PORT:-3000}",
    "lint": "eslint ."
  },
  "dependencies": {
    "next": "14.2.31",
    "react": "18.2.0",
    "react-dom": "18.2.0"
  },
  "devDependencies": {
    "@types/node": "^20.11.0",
    "@types/react": "^18.2.66",
    "@types/react-dom": "^18.2.22",
    "autoprefixer": "^10.4.20",
    "eslint": "^9.0.0",
    "eslint-config-next": "14.2.31",
    "postcss": "^8.4.47",
    "tailwindcss": "^3.4.10",
    "typescript": "^5.4.5"
  },
  "engines": { "node": ">=18" }
}
JSON
)"

ensure_file "$WEB_DIR/tsconfig.json" "$(cat <<'JSON'
{
  "compilerOptions": {
    "target": "ES2020",
    "lib": ["dom", "dom.iterable", "es2020"],
    "allowJs": false,
    "skipLibCheck": true,
    "strict": true,
    "noEmit": true,
    "module": "ESNext",
    "moduleResolution": "Bundler",
    "resolveJsonModule": true,
    "isolatedModules": true,
    "jsx": "preserve",
    "baseUrl": ".",
    "paths": { "@/*": ["src/*"] }
  },
  "include": ["next-env.d.ts", "src/**/*", ".next/types/**/*.ts"],
  "exclude": ["node_modules"]
}
JSON
)"

ensure_file "$WEB_DIR/next.config.mjs" "$(cat <<'JS'
/** @type {import('next').NextConfig} */
const nextConfig = {
  reactStrictMode: true
};
export default nextConfig;
JS
)"

ensure_dir "$WEB_DIR/src/app"
ensure_dir "$WEB_DIR/src/components/ui"
ensure_dir "$WEB_DIR/src/lib"
ensure_dir "$WEB_DIR/styles"

ensure_file "$WEB_DIR/src/lib/data.ts" "$(cat <<'TS'
export type Property = { id: string; title: string; location: string; price: number; image?: string };

export function getApiBase() {
  return process.env.NEXT_PUBLIC_API_URL || "http://localhost:4000";
}

export async function fetchProperties(): Promise<Property[]> {
  const base = getApiBase();
  const res = await fetch(`${base}/properties`, { headers: { "content-type": "application/json" }});
  if (!res.ok) throw new Error("Failed to fetch properties");
  return res.json() as Promise<Property[]>;
}
TS
)"

ensure_file "$WEB_DIR/src/app/layout.tsx" "$(cat <<'TSX'
export const metadata = {
  title: "KMT Land Properties",
  description: "Simple listing powered by API"
};

import "@/styles/globals.css";

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en" suppressHydrationWarning>
      <body className="min-h-screen bg-white text-slate-900 antialiased">{children}</body>
    </html>
  );
}
TSX
)"

ensure_file "$WEB_DIR/src/app/page.tsx" "$(cat <<'TSX'
import { fetchProperties } from "@/src/lib/data";
import Card from "@/src/components/ui/Card";
import Button from "@/src/components/ui/Button";
import Badge from "@/src/components/ui/Badge";

export default async function HomePage() {
  const items = await fetchProperties();

  return (
    <main className="container mx-auto px-4 py-8 space-y-6">
      <header className="space-y-2">
        <h1 className="text-3xl font-bold tracking-tight">KMT Land Properties</h1>
        <p className="text-slate-600">
          البيانات مباشرة من API على <code>/properties</code>
        </p>
        <div className="flex gap-3">
          <Button>Explore</Button>
          <Button variant="outline">Contact</Button>
        </div>
      </header>

      <ul className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
        {items.map((p) => (
          <li key={p.id}>
            <Card className="space-y-3">
              {p.image ? (
                <img src={p.image} alt={p.title} className="w-full h-40 object-cover rounded-xl" />
              ) : null}
              <div className="space-y-1">
                <div className="flex items-center justify-between gap-3">
                  <h3 className="font-semibold">{p.title}</h3>
                  <Badge>{p.location}</Badge>
                </div>
                <div className="font-semibold">{p.price.toLocaleString()} EGP</div>
              </div>
            </Card>
          </li>
        ))}
      </ul>
    </main>
  );
}
TSX
)"

ensure_file "$WEB_DIR/src/components/ui/Button.tsx" "$(cat <<'TSX'
'use client';
type Props = React.ButtonHTMLAttributes<HTMLButtonElement> & { variant?: "solid" | "outline" };
export default function Button({ className = "", variant = "solid", ...props }: Props) {
  const base = variant === "outline" ? "btn btn-outline" : "btn";
  return <button className={`${base} ${className}`} {...props} />;
}
TSX
)"

ensure_file "$WEB_DIR/src/components/ui/Card.tsx" "$(cat <<'TSX'
type Props = { className?: string; children: React.ReactNode };
export default function Card({ className = "", children }: Props) {
  return <div className={`card ${className}`}>{children}</div>;
}
TSX
)"

ensure_file "$WEB_DIR/src/components/ui/Badge.tsx" "$(cat <<'TSX'
type Props = { children: React.ReactNode; className?: string };
export default function Badge({ children, className = "" }: Props) {
  return <span className={`badge ${className}`}>{children}</span>;
}
TSX
)"

# ===== 3) Tailwind =====
ensure_file "$WEB_DIR/postcss.config.js" "$(cat <<'JS'
module.exports = {
  plugins: {
    tailwindcss: {},
    autoprefixer: {},
  },
};
JS
)"

ensure_file "$WEB_DIR/tailwind.config.ts" "$(cat <<'TS'
import type { Config } from "tailwindcss";
const config: Config = {
  content: [
    "./src/**/*.{js,ts,jsx,tsx,mdx}"
  ],
  theme: {
    extend: {
      container: { center: true, padding: "1rem" }
    },
  },
  plugins: [],
};
export default config;
TS
)"

ensure_file "$WEB_DIR/styles/globals.css" "$(cat <<'CSS'
@tailwind base;
@tailwind components;
@tailwind utilities;

.btn {
  @apply inline-flex items-center justify-center rounded-md px-4 py-2 text-sm font-medium bg-slate-900 text-white hover:bg-slate-800 transition;
}
.btn-outline {
  @apply inline-flex items-center justify-center rounded-md px-4 py-2 text-sm font-medium border border-slate-300 hover:bg-slate-50 transition;
}
.card {
  @apply rounded-xl border border-slate-200 p-4 shadow-sm bg-white;
}
.badge {
  @apply inline-flex items-center rounded-full bg-slate-100 text-slate-700 px-3 py-1 text-xs font-medium;
}
CSS
)"

ensure_file "$WEB_DIR/.env.local" "NEXT_PUBLIC_API_URL=http://localhost:4000\n"

# ===== 4) Makefile (اختياري: يشغّل dev/clean بسرعة) =====
ensure_file "$ROOT/Makefile" "$(cat <<'MK'
SHELL := /bin/bash
.ONESHELL:
.SHELLFLAGS := -eu -o pipefail -c
MAKEFLAGS += --no-builtin-rules
.DELETE_ON_ERROR:

PM ?= npm
API_DIR := services/api
WEB_DIR := apps/web

.PHONY: info install dev clean

info:
	@echo "PM      : $(PM)"
	@echo "API_DIR : $(API_DIR)"
	@echo "WEB_DIR : $(WEB_DIR)"

install:
	HUSKY=0 $(PM) --version >/dev/null
	cd $(API_DIR) && HUSKY=0 $(PM) install
	cd $(WEB_DIR) && HUSKY=0 $(PM) install

dev:
	export NEXT_PUBLIC_API_URL=$${NEXT_PUBLIC_API_URL:-http://localhost:4000}; \
	( cd $(API_DIR) && PORT=$${API_PORT:-4000} $(PM) run dev ) & \
	sleep 2; \
	( cd $(WEB_DIR) && HOST=0.0.0.0 PORT=$${WEB_PORT:-3000} $(PM) run dev ) & \
	echo "-------------------------------------------"; \
	echo "API:  http://localhost:$${API_PORT:-4000}"; \
	echo "WEB:  http://localhost:$${WEB_PORT:-3000}"; \
	echo "Stop: Ctrl+C"; \
	wait

clean:
	rm -rf **/node_modules **/.next **/dist **/.turbo **/.cache 2>/dev/null || true
	find . -type f -name "*.log" -delete 2>/dev/null || true
MK
)"

# ===== 5) dev.sh (يشغّل كل حاجة بزر واحد) =====
ensure_file "$ROOT/scripts/dev.sh" "$(cat <<'SH'
#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd -P)"
cd "$ROOT"

# ثبّت تبعيات العمل
HUSKY=0 npm --version >/dev/null || true
( cd services/api && HUSKY=0 npm install ) || true
( cd apps/web     && HUSKY=0 npm install ) || true

# ARM SWC (اختياري)
ARCH="$(uname -m || echo unknown)"
if [[ "$ARCH" == "aarch64" || "$ARCH" == "arm64" ]]; then
  ( cd apps/web && npm i -D @next/swc-linux-arm64-gnu@14.2.31 >/dev/null 2>&1 || true )
fi

# قتل بورتات قديمة
kill_port () {
  local p="$1"
  if command -v fuser >/dev/null 2>&1; then fuser -k "${p}/tcp" 2>/dev/null || true
  elif command -v lsof  >/dev/null 2>&1; then kill -9 "$(lsof -ti tcp:$p)" 2>/dev/null || true
  fi
}
kill_port 4000
kill_port 3000

export NEXT_PUBLIC_API_URL="${NEXT_PUBLIC_API_URL:-http://localhost:4000}"

( cd services/api && PORT="${API_PORT:-4000}" npm run dev ) & API_PID=$!
sleep 2
( cd apps/web && HOST=0.0.0.0 PORT="${WEB_PORT:-3000}" npm run dev ) & WEB_PID=$!

echo "-------------------------------------------"
echo "API:  http://localhost:${API_PORT:-4000}"
echo "WEB:  http://localhost:${WEB_PORT:-3000}"
echo "Stop: Ctrl+C"
echo "-------------------------------------------"

wait
SH
)"

# ===== 6) CRLF و صلاحيات =====
for f in Makefile scripts/dev.sh scripts/setup_all.sh \
         "$API_DIR"/src/**/*.ts "$WEB_DIR"/src/**/*.{ts,tsx} \
         "$WEB_DIR"/styles/globals.css \
         "$WEB_DIR"/tailwind.config.ts "$WEB_DIR"/postcss.config.js; do
  [ -e "$f" ] && crlf_fix "$f"
done

chmod +x scripts/dev.sh scripts/setup_all.sh 2>/dev/null || true

# ===== 7) تثبيت تبعيات الأساس =====
green "• Installing dependencies…"
( cd "$API_DIR" && HUSKY=0 $PM install )
( cd "$WEB_DIR" && HUSKY=0 $PM install )

# ===== 8) تشغيل مباشرة (إلا لو NO_START=1) =====
if [ "${NO_START:-0}" = "1" ]; then
  green "✅ جاهز. للتشغيل: ./scripts/dev.sh  أو  make dev"
else
  green "▶ بدء التشغيل الآن…"
  exec ./scripts/dev.sh
fi

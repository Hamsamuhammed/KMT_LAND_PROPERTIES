#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd -P)"; cd "$ROOT"
WEB_DIR="apps/web"; API_DIR="services/api"

echo "[*] root: $ROOT"

# Flatten Aqario/Aqario مرة واحدة لو موجود
if [ -d "Aqario" ]; then
  echo "[*] flattening nested Aqario/ …"
  shopt -s dotglob nullglob
  for p in Aqario/*; do
    b="$(basename "$p")"
    [ -e "$b" ] && echo "  - skip $b (exists)" || mv "$p" .
  done
  rmdir Aqario 2>/dev/null || true
fi

# CRLF -> LF
find . -type f \( -name "*.sh" -o -name "Makefile" -o -name "*.ts" -o -name "*.tsx" \) -print0 \
 | xargs -0 -r sed -i 's/\r$//'

# بيئة
mkdir -p "$WEB_DIR/src/lib" "$API_DIR"
[ -f "$API_DIR/.env" ] || printf "PORT=4000\n" > "$API_DIR/.env"
[ -f "$WEB_DIR/.env.local" ] || printf "NEXT_PUBLIC_API_URL=http://localhost:4000\n" > "$WEB_DIR/.env.local"

# lib/data.ts لو ناقص
if [ ! -f "$WEB_DIR/src/lib/data.ts" ]; then
  cat > "$WEB_DIR/src/lib/data.ts" <<'TS'
export type Property = { id: string; title: string; location: string; price: number; image?: string };
export function getApiBase(){ return process.env.NEXT_PUBLIC_API_URL || 'http://localhost:4000'; }
export async function fetchJSON<T>(path: string, init?: RequestInit): Promise<T> {
  const base = getApiBase();
  const res = await fetch(`${base}${path}`, { ...(init||{}), headers:{'content-type':'application/json', ...(init?.headers||{})} });
  if (!res.ok) throw new Error(`HTTP ${res.status}`);
  return res.json() as Promise<T>;
}
TS
fi

# تثبيت موحّد (منع نسخ React مزدوجة)
rm -rf node_modules "$WEB_DIR/node_modules" "$API_DIR/node_modules" \
       package-lock.json "$WEB_DIR/package-lock.json" "$API_DIR/package-lock.json" pnpm-lock.yaml yarn.lock || true
HUSKY=0 npm install
HUSKY=0 npm i -w "$WEB_DIR"
HUSKY=0 npm i -w "$API_DIR" || true
npm dedupe || true

# ARM SWC (اختياري)
ARCH="$(uname -m || echo unknown)"
if [[ "$ARCH" == "aarch64" || "$ARCH" == "arm64" ]]; then
  ( cd "$WEB_DIR" && npm i -D @next/swc-linux-arm64-gnu@14.2.31 >/dev/null 2>&1 || true )
fi

# اقفل بورتات قديمة
for p in 4000 3000; do fuser -k ${p}/tcp 2>/dev/null || true; done

# شغّل
PORT_API="${PORT_API:-4000}"; PORT_WEB="${PORT_WEB:-3000}"
export NEXT_PUBLIC_API_URL="${NEXT_PUBLIC_API_URL:-http://localhost:${PORT_API}}"

( cd "$API_DIR" && PORT="$PORT_API" npm run dev ) & API_PID=$!
sleep 2
( cd "$WEB_DIR" && HOST=0.0.0.0 PORT="$PORT_WEB" npm run dev ) & WEB_PID=$!

echo "-------------------------------------------"
echo "API:  http://localhost:$PORT_API"
echo "WEB:  http://localhost:$PORT_WEB"
echo "Stop: Ctrl+C"
echo "-------------------------------------------"
wait

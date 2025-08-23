#!/usr/bin/env bash
set -Eeuo pipefail

# ========= helpers =========
log(){ printf "\n\033[1;36m%s\033[0m\n" "$*"; }
ok(){  printf "\033[1;32m✓ %s\033[0m\n" "$*"; }
warn(){printf "\033[1;33m⚠ %s\033[0m\n" "$*"; }
err(){ printf "\033[1;31m✗ %s\033[0m\n" "$*"; }

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
cd "$ROOT"

# ========= 0) تثبيت بسيط لو ناقص أدوات مفيدة =========
if ! command -v ss >/dev/null 2>&1; then
  warn "ss غير موجود (اختياري). لو معاك sudo ممكن: sudo apt update && sudo apt install -y iproute2"
fi

# ========= 1) فض تداخل Aqario/Aqario إن وجد =========
if [ -d "Aqario" ]; then
  log "📦 دمج ./Aqario/* في الجذر (بدون الكتابة فوق الموجود)…"
  shopt -s dotglob nullglob
  for p in Aqario/*; do
    base="$(basename "$p")"
    if [ -e "$base" ]; then
      warn "تخطي عنصر موجود بالفعل: $base"
    else
      mv "$p" .
      ok "نقل: $base"
    fi
  done
  rmdir Aqario || true
fi

# ========= 2) تأكيد المسارات الأساسية =========
WEB_DIR="apps/web"
API_DIR="services/api"
mkdir -p "$WEB_DIR" "$API_DIR"

# ========= 3) منع تضارب React: تنظيف node_modules والـ lockfiles المحلية =========
log "🧹 تنظيف node_modules والـ lockfiles المحلية داخل الويب والـ API…"
rm -rf "$WEB_DIR/node_modules" "$API_DIR/node_modules" \
       "$WEB_DIR/package-lock.json" "$API_DIR/package-lock.json" \
       "$WEB_DIR/yarn.lock" "$API_DIR/yarn.lock" || true

# ========= 4) ملفات البيئة =========
log "🗂️ تجهيز ملفات البيئة…"
[ -f "$API_DIR/.env" ] || printf "PORT=4000\n" > "$API_DIR/.env"
[ -f "$WEB_DIR/.env.local" ] || printf "NEXT_PUBLIC_API_URL=http://localhost:4000\n" > "$WEB_DIR/.env.local"
ok "env جاهزة"

# ========= 5) ترقيع 'use client' للمكوّن المسبب للخطأ =========
RS_FILE="$WEB_DIR/src/components/ResponsiveSearch.tsx"
if [ -f "$RS_FILE" ]; then
  if ! grep -q "^'use client';" "$RS_FILE"; then
    sed -i "1i'use client';" "$RS_FILE"
    ok "أُضيف 'use client' إلى $RS_FILE"
  fi
fi

# ========= 6) تثبيت تبعيات من الجذر + لكل جزء (بدون Husky) =========
log "📦 تثبيت التبعيات (HUSKY=0)…"
HUSKY=0 npm install

# تثبيت داخل الـ API والويب لضمان تنزيل المحليّات اللازمة
( cd "$API_DIR" && HUSKY=0 npm install )
( cd "$WEB_DIR" && HUSKY=0 npm install )

# ========= 7) SWC لـ ARM (Android UserLAnd) إن احتجنا =========
ARCH="$(uname -m || echo unknown)"
if [[ "$ARCH" == "aarch64" || "$ARCH" == "arm64" ]]; then
  log "🔧 محاولة تثبيت @next/swc-linux-arm64-gnu للويب (لو مش متثبت)…"
  ( cd "$WEB_DIR" && npm i -D @next/swc-linux-arm64-gnu@14.2.31 || true )
fi

# ========= 8) إغلاق أي عمليات على 4000/3000 =========
kill_port(){
  local port="$1"
  if command -v fuser >/dev/null 2>&1; then
    fuser -k "${port}/tcp" 2>/dev/null || true
  elif command -v lsof >/dev/null 2>&1; then
    kill -9 "$(lsof -ti tcp:$port)" 2>/dev/null || true
  else
    # fallback باستخدام ss + awk
    local pids
    pids="$(ss -lptn 2>/dev/null | awk -v p=":$port" '$4 ~ p {print $7}' | sed 's/.*pid=\([0-9]\+\).*/\1/')" || true
    [ -n "${pids:-}" ] && kill -9 $pids 2>/dev/null || true
  fi
}
log "⛔ إغلاق المنافذ 4000 و 3000 إن لزم…"
kill_port 4000
kill_port 3000
ok "المنافذ جاهزة"

# ========= 9) تشغيل API + Web معًا =========
log "🚀 تشغيل الخوادم… (Ctrl+C للإيقاف)"
trap 'warn "إيقاف…"; kill 0 2>/dev/null || true' INT TERM EXIT

API_PORT="${API_PORT:-4000}"
WEB_PORT="${WEB_PORT:-3000}"
export NEXT_PUBLIC_API_URL="${NEXT_PUBLIC_API_URL:-http://localhost:$API_PORT}"

(
  cd "$API_DIR"
  PORT="$API_PORT" npm run dev
) & API_PID=$!

(
  cd "$WEB_DIR"
  HOST="${HOST:-0.0.0.0}" PORT="$WEB_PORT" npm run dev
) & WEB_PID=$!

sleep 2
echo "-------------------------------------------"
echo "API:  http://localhost:$API_PORT"
echo "WEB:  http://localhost:$WEB_PORT"
echo "Stop: Ctrl+C"
echo "-------------------------------------------"

# انتظر العمليتين
wait

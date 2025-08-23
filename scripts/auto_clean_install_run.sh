#!/usr/bin/env bash
set -Eeuo pipefail

# =========================
# Aqario - Auto Clean • Install • Run
# نسخة أوتوماتيك — بدون أسئلة
# =========================

ROOT="$(pwd)"

# كشف مجلد الويب
detect_web_dir() {
  for d in "apps/web" "property-platform" "src/frontend" "frontend" ; do
    if [ -f "$ROOT/$d/package.json" ]; then
      echo "$d"; return 0
    fi
  done
  return 1
}

# كشف مجلد الـ API
detect_api_dir() {
  for d in "services/api" "src/backend" "backend" ; do
    if [ -f "$ROOT/$d/package.json" ]; then
      echo "$d"; return 0
    fi
  done
  return 1
}

WEB_DIR="$(detect_web_dir || true)"
API_DIR="$(detect_api_dir || true)"

if [ -z "${WEB_DIR:-}" ] && [ -z "${API_DIR:-}" ]; then
  echo "❌ لا يوجد Web أو API. تأكد من المسارات."
  exit 1
fi

# اختيار مدير الحزم
NODE_PM=""
if command -v pnpm >/dev/null 2>&1; then NODE_PM="pnpm"
elif command -v npm  >/dev/null 2>&1; then NODE_PM="npm"
elif command -v yarn >/dev/null 2>&1; then NODE_PM="yarn"
else
  echo "❌ لم يتم العثور على pnpm أو npm أو yarn. رجاءً ثبّت Node.js."
  exit 1
fi

hr() { printf "\n%s\n" "──────────────────────────────────────────"; }

# تنظيف المشروع
clean_repo() {
  hr; echo "🧹 تنظيف المشروع..."
  if command -v git >/dev/null 2>&1 && [ -d .git ]; then
    git reset --hard >/dev/null 2>&1 || true
    git clean -Xdf || true
  fi
  rm -rf **/node_modules 2>/dev/null || true
  rm -rf **/.next **/dist **/build **/.turbo **/.cache 2>/dev/null || true
  find . -type f -name "*.log" -delete 2>/dev/null || true
  echo "✅ تم التنظيف."
}

# تثبيت وتشغيل الـ API
install_api() {
  [ -z "${API_DIR:-}" ] && return 0
  hr; echo "📦 تثبيت الـAPI → $API_DIR"
  cd "$ROOT/$API_DIR"
  case "$NODE_PM" in pnpm) pnpm install ;; npm) npm install ;; yarn) yarn install ;; esac
}
run_api() {
  [ -z "${API_DIR:-}" ] && return 0
  hr; echo "🚀 تشغيل الـAPI..."
  cd "$ROOT/$API_DIR"
  if grep -q '"dev"' package.json; then ${NODE_PM} run dev &
  elif grep -q '"start"' package.json; then ${NODE_PM} start &
  else node dist/index.js 2>/dev/null || node src/index.js 2>/dev/null || true & fi
  sleep 1; echo "🔗 API: http://localhost:4000"
}

# تثبيت وتشغيل الويب
install_web() {
  [ -z "${WEB_DIR:-}" ] && return 0
  hr; echo "📦 تثبيت الويب → $WEB_DIR"
  cd "$ROOT/$WEB_DIR"
  case "$NODE_PM" in pnpm) pnpm install ;; npm) npm install ;; yarn) yarn install ;; esac
}
run_web_dev() {
  [ -z "${WEB_DIR:-}" ] && return 0
  hr; echo "🖥️ تشغيل الويب (Dev)..."
  cd "$ROOT/$WEB_DIR"
  if grep -q '"dev"' package.json; then ${NODE_PM} run dev &
  elif grep -q '"start"' package.json; then ${NODE_PM} start &
  else echo "⚠️ لا يوجد أمر dev/start — شغّله يدويًا من $WEB_DIR"; return 0; fi
  sleep 1; echo "🔗 Web: http://localhost:3000"
}

# تنفيذ أوتوماتيك
echo "🚀 Auto Mode: تنظيف + تثبيت + تشغيل"
echo "📁 WEB: ${WEB_DIR:-none}"
echo "📁 API: ${API_DIR:-none}"

clean_repo
install_api; run_api
install_web; run_web_dev

hr
echo "✅ المشروع شغال في وضع التطوير."
echo "🌐 Web: http://localhost:3000    🔌 API: http://localhost:4000"
wait

#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.."; pwd)"

echo "🧹 Cleaning previous installs..."
# امسح node_modules والـ lockfiles في أول 3 طبقات بس (تجنب العمق الكبير)
find "$ROOT" -maxdepth 3 -name node_modules -type d -prune -exec rm -rf {} + || true
find "$ROOT" -maxdepth 3 \( -name package-lock.json -o -name yarn.lock -o -name pnpm-lock.yaml \) -exec rm -f {} + || true

echo "🔎 Detecting Web app directory..."
CANDIDATES=(
  "$ROOT/apps/web"
  "$ROOT/property-platform/property-platform"
  "$ROOT/property-platform"
)
WEB_DIR=""
for c in "${CANDIDATES[@]}"; do
  if [ -f "$c/package.json" ]; then WEB_DIR="$c"; break; fi
done
if [ -z "${WEB_DIR}" ]; then
  echo "❌ لم أجد تطبيق Web. ضيفي مسار الويب في CANDIDATES جوه السكربت."
  exit 1
fi
echo "✅ WEB_DIR = $WEB_DIR"

API_DIR="$ROOT/services/api"
if [ ! -f "$API_DIR/package.json" ]; then
  echo "❌ لم أجد API في services/api"
  exit 1
fi

echo "📦 Installing API deps..."
(cd "$API_DIR" && npm install)

echo "📦 Installing Web deps..."
(cd "$WEB_DIR" && npm install)

# تأكيد ملفات Tailwind/PostCSS لو الويب Next
if [ -d "$WEB_DIR/src" ]; then
  mkdir -p "$WEB_DIR/src/styles"
  [ -f "$WEB_DIR/postcss.config.js" ] || cat > "$WEB_DIR/postcss.config.js" <<'EOF'
module.exports = { plugins: { tailwindcss: {}, autoprefixer: {} } };
EOF
  [ -f "$WEB_DIR/tailwind.config.js" ] || cat > "$WEB_DIR/tailwind.config.js" <<'EOF'
module.exports = {
  content: ["./src/**/*.{js,ts,jsx,tsx}"],
  theme: { extend: { container: { center: true, padding: "1rem" } } },
  darkMode: "class",
  plugins: [],
};
EOF
  grep -q "@tailwind base" "$WEB_DIR/src/styles/globals.css" 2>/dev/null || cat > "$WEB_DIR/src/styles/globals.css" <<'EOF'
@tailwind base;
@tailwind components;
@tailwind utilities;
html{scroll-behavior:smooth}
body{ @apply bg-gray-50 text-gray-900; }
EOF
fi

echo "🛑 Killing previous dev servers..."
pkill -f "ts-node-dev" 2>/dev/null || true
pkill -f "next dev" 2>/dev/null || true

echo "🚀 Starting API + Web..."
# API
(cd "$API_DIR" && npm run dev) & API_PID=$!
sleep 2
# WEB
export NEXT_PUBLIC_API_URL="http://localhost:4000"
if [ -f "$WEB_DIR/package.json" ]; then
  (cd "$WEB_DIR" && npm run dev) & WEB_PID=$!
else
  echo "⚠️ package.json غير موجود في $WEB_DIR"
fi

trap 'kill $API_PID $WEB_PID 2>/dev/null || true' EXIT

echo "-------------------------------------------"
echo "✅ RUNNING!"
echo "API  → http://localhost:4000/api/health"
echo "WEB  → http://localhost:3000"
echo "للايقاف: Ctrl + C"
echo "-------------------------------------------"

wait

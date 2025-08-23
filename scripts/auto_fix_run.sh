#!/usr/bin/env bash
set -euo pipefail

echo "🚀 Auto Fix, Clean & Run — Aqario"

ROOT="$(pwd)"

# 🧹 Step 0 — Clean repo
echo "🧹 Cleaning node_modules, caches, logs..."
rm -rf "$ROOT"/**/node_modules 2>/dev/null || true
rm -rf "$ROOT"/**/.next "$ROOT"/**/dist "$ROOT"/**/build "$ROOT"/**/.turbo "$ROOT"/**/.cache 2>/dev/null || true
find "$ROOT" -type f -name "*.log" -delete 2>/dev/null || true
echo "✅ Clean done."

# 1️⃣ Fix husky not found
if grep -q '"prepare": "husky install"' package.json 2>/dev/null; then
    if ! command -v husky >/dev/null 2>&1; then
        echo "🔧 Husky not found — installing..."
        npm install --save-dev husky >/dev/null 2>&1 || true
        npx husky install >/dev/null 2>&1 || true
    else
        echo "✅ Husky installed."
    fi
else
    echo "ℹ️ No husky prepare script — skipping."
fi

# 2️⃣ Fix git index corruption
if [ -d .git ]; then
    if ! git status >/dev/null 2>&1; then
        echo "🔧 Fixing corrupted git index..."
        rm -f .git/index
        git reset
        echo "✅ Git index rebuilt."
    else
        echo "✅ Git index OK."
    fi
else
    echo "ℹ️ Not a git repo — skipping index check."
fi

# 3️⃣ Detect API and Web dirs
WEB_DIR=""
API_DIR=""
for d in "apps/web" "property-platform" "src/frontend" "frontend" ; do
    if [ -f "$ROOT/$d/package.json" ]; then WEB_DIR="$d"; break; fi
done
for d in "services/api" "src/backend" "backend" ; do
    if [ -f "$ROOT/$d/package.json" ]; then API_DIR="$d"; break; fi
done
echo "📁 WEB: ${WEB_DIR:-none}"
echo "📁 API: ${API_DIR:-none}"

# 4️⃣ Install and run API
if [ -n "$API_DIR" ]; then
    echo "📦 Installing API deps..."
    cd "$ROOT/$API_DIR"
    npm install || yarn install || pnpm install
    echo "🚀 Starting API..."
    npm run dev &  # لو عايز prod غيّرها لـ npm start
    cd "$ROOT"
else
    echo "⚠️ No API dir found."
fi

# 5️⃣ Install and run Web (Next.js)
if [ -n "$WEB_DIR" ]; then
    echo "📦 Installing Web deps..."
    cd "$ROOT/$WEB_DIR"
    npm install || yarn install || pnpm install
    echo "🚀 Starting Web on 0.0.0.0..."
    npm run dev -- -H 0.0.0.0 &
    cd "$ROOT"
else
    echo "⚠️ No Web dir found."
fi

echo "🌐 Web: http://localhost:3000"
echo "🔌 API: http://localhost:4000"
wait

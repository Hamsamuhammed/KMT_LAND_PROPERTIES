#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")"/.. && pwd)"
echo "[*] Root: $ROOT"

# لو المشروع متعشّش Aqario/Aqario انقله لفوق
if [ -d "$ROOT/Aqario" ] && [ -f "$ROOT/Aqario/package.json" ]; then
  echo "[*] Flatten nested Aqario/…"
  shopt -s dotglob
  mv "$ROOT/Aqario/"* "$ROOT/" || true
  rmdir "$ROOT/Aqario" || true
  shopt -u dotglob
fi

echo "[*] Deep clean (node_modules/.next/dist/lockfiles)…"
find "$ROOT" -type d -name "node_modules" -prune -exec rm -rf {} + 2>/dev/null || true
find "$ROOT" -type d -name ".next" -prune -exec rm -rf {} + 2>/dev/null || true
find "$ROOT" -type d -name "dist" -prune -exec rm -rf {} + 2>/dev/null || true
find "$ROOT" -type f -name "package-lock.json" -delete 2>/dev/null || true
find "$ROOT" -type f -name "pnpm-lock.yaml" -delete 2>/dev/null || true
find "$ROOT" -type f -name "yarn.lock" -delete 2>/dev/null || true

echo "[*] Detect workspaces or sub-apps…"
cd "$ROOT"

install_in() {
  local dir="$1"
  if [ -f "$dir/package.json" ]; then
    echo "  - Installing in $dir"
    (cd "$dir" && (npm ci || npm install))
  fi
}

if [ -f package.json ] && grep -q '"workspaces"' package.json 2>/dev/null; then
  echo "  → Using workspaces at root"
  npm install
else
  # شائعة: api + web
  install_in "$ROOT/api"
  install_in "$ROOT/web"
  # لو مفيش تقسيم، نزّل في الجذر
  if [ ! -d "$ROOT/api" ] && [ ! -d "$ROOT/web" ]; then
    install_in "$ROOT"
  fi
fi

echo "[*] Rebuild step (optional)…"
# جرّب build لو موجود
if [ -f "$ROOT/web/package.json" ] && jq -e '.scripts.build' "$ROOT/web/package.json" >/dev/null 2>&1; then
  echo "  - Building web/"
  (cd "$ROOT/web" && npm run build || true)
fi
if [ -f "$ROOT/api/package.json" ] && jq -e '.scripts.build' "$ROOT/api/package.json" >/dev/null 2>&1; then
  echo "  - Building api/"
  (cd "$ROOT/api" && npm run build || true)
fi

echo "[*] Done."

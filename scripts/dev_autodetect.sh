#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")"/.. && pwd)"
echo "[*] Root: $ROOT"

# مرشحين الويب (أولوية مرتبة)
WEB_CANDIDATES=(
  "$ROOT/property-platform"
  "$ROOT/apps/web"
  "$ROOT/my-turborepo/apps/web"
  "$ROOT/src/frontend"
  "$ROOT"
)

# مرشحين API (أولوية مرتبة)
API_CANDIDATES=(
  "$ROOT/services/api"
  "$ROOT/services/property-service"
  "$ROOT/services/user-service"
  "$ROOT/services/ai-service"
  "$ROOT/apps/admin"
  "$ROOT"
)

has_pkg() { [ -f "$1/package.json" ]; }
has_script() { has_pkg "$1" && grep -q "\"$2\"" "$1/package.json"; }

install_in() {
  local dir="$1"
  if has_pkg "$dir"; then
    echo "  - Installing deps in: $dir"
    (cd "$dir" && (npm ci || npm install))
  fi
}

run_in_bg() {
  local dir="$1" scr="$2" name="$3"
  echo "  - Starting $name: (cd $dir && npm run $scr)"
  (cd "$dir" && npm run "$scr") & echo $! > "$ROOT/.pid-$name"
}

pick_first() {
  local script="$1"; shift
  for d in "$@"; do
    if has_script "$d" "$script"; then echo "$d"; return 0; fi
  done
  return 1
}

echo "[*] Detecting WEB app…"
WEB_DIR="$(pick_first dev "${WEB_CANDIDATES[@]}")" || WEB_DIR=""
[ -n "$WEB_DIR" ] && echo "  -> WEB at: $WEB_DIR" || echo "  -> No WEB dev script found."

echo "[*] Detecting API app…"
API_DIR="$(pick_first dev "${API_CANDIDATES[@]}")" || API_DIR=""
[ -n "$API_DIR" ] && echo "  -> API at: $API_DIR" || echo "  -> No API dev script found."

# Deep clean خفيف اختياري
echo "[*] Quick clean (optional)…"
find "$ROOT" -maxdepth 2 -type d -name "node_modules" -prune -exec echo "  rm -rf {}" \; >/dev/null || true

echo "[*] Installing deps…"
[ -n "$WEB_DIR" ] && install_in "$WEB_DIR"
[ -n "$API_DIR" ] && install_in "$API_DIR"
# لو الاتنين فاضيين، جرّب الجذر
if [ -z "$WEB_DIR" ] && [ -z "$API_DIR" ] && has_pkg "$ROOT"; then
  install_in "$ROOT"
fi

echo "[*] Starting apps…"
STARTED=0
if [ -n "$API_DIR" ]; then
  run_in_bg "$API_DIR" dev "api"; STARTED=$((STARTED+1))
fi
if [ -n "$WEB_DIR" ]; then
  run_in_bg "$WEB_DIR" dev "web"; STARTED=$((STARTED+1))
fi
# لو ولا واحد اتلقط، جرّب الجذر
if [ "$STARTED" -eq 0 ] && has_script "$ROOT" dev; then
  run_in_bg "$ROOT" dev "root"; STARTED=1
fi

if [ "$STARTED" -eq 0 ]; then
  echo "[!] لم أجد أي package.json فيه سكريبت dev. افتح package.json المناسب وأضف سكريبت dev."
  exit 1
fi

echo
echo "[*] توقع المنافذ:"
echo "  - API عادة على http://localhost:4000 أو حسب السكربت"
echo "  - WEB عادة على http://localhost:3000 (Next.js)"
echo
echo "[*] Ctrl+C لإيقاف — هيوقف كل البروسيسز"

trap 'echo; echo "[*] Stopping…"; pkill -P $$ || true' INT
wait

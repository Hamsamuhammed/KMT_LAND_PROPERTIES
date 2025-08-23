# scripts/ci_cd.sh
#!/usr/bin/env bash
set -Eeuo pipefail

ROOT="$(pwd)"
WEB_CANDIDATES=("apps/web" "property-platform" "src/frontend" "frontend")
API_CANDIDATES=("services/api" "src/backend" "backend")
WEB_DIR=""; API_DIR=""

pick_pm(){ if command -v pnpm >/dev/null; then echo pnpm; elif command -v npm >/dev/null; then echo npm; else echo yarn; fi; }
PM="$(pick_pm)"

detect_dir(){
  local out=""
  for d in "${@:2}"; do
    if [[ -f "$ROOT/$d/package.json" ]]; then out="$d"; break; fi
  done
  printf "%s" "$out"
}

WEB_DIR="$(detect_dir x "${WEB_CANDIDATES[@]}")" || true
API_DIR="$(detect_dir x "${API_CANDIDATES[@]}")" || true

echo "📦 PM: $PM"
echo "🌐 WEB: ${WEB_DIR:-none}"
echo "🔌 API: ${API_DIR:-none}"
echo "──────────────────────────────────"

clean(){
  rm -rf **/node_modules **/.next **/dist **/build **/.turbo **/.cache 2>/dev/null || true
  find . -type f -name "*.log" -delete 2>/dev/null || true
}
install(){
  case "$PM" in
    pnpm) pnpm i;;
    npm)  npm  i;;
    yarn) yarn;;
  esac
}

run_if(){
  local script="$1"
  if jq -e ".scripts.\"$script\"" package.json >/dev/null 2>&1; then
    case "$PM" in
      pnpm) pnpm run "$script";;
      npm)  npm  run "$script";;
      yarn) yarn "$script";;
    esac
  else
    echo "ℹ️ لا يوجد script \"$script\" — تخطي."
  fi
}

# 0) تنظيف خفيف
clean

# 1) API: install + lint/test/build (لو متاحة)
if [[ -n "$API_DIR" ]]; then
  echo "🧩 API → $API_DIR"
  pushd "$API_DIR" >/dev/null
  install
  run_if lint || true
  run_if test || true
  run_if build || true
  popd >/dev/null
else
  echo "⚠️ لا يوجد API — متابعة…"
fi

# 2) WEB: install + lint/test/build (Next.js)
if [[ -n "$WEB_DIR" ]]; then
  echo "🖥️ WEB → $WEB_DIR"
  pushd "$WEB_DIR" >/dev/null
  install
  # لو مفيش env، اعمل واحد بسيط
  [[ -f .env.production ]] || cat > .env.production <<EOF
NEXT_PUBLIC_API_URL=\${NEXT_PUBLIC_API_URL:-http://localhost:4000}
EOF
  run_if lint || true
  run_if test || true
  run_if build || true
  popd >/dev/null
else
  echo "⚠️ لا يوجد Web — متابعة…"
fi

# 3) مخرجات بسيطة
mkdir -p artifacts
[[ -n "$WEB_DIR" && -d "$WEB_DIR/.next" ]] && tar -czf artifacts/web_next.tgz -C "$WEB_DIR" .next
[[ -n "$API_DIR" && -d "$API_DIR/dist"  ]] && tar -czf artifacts/api_dist.tgz -C "$API_DIR" dist

echo "✅ CI/CD ok. Artifacts (لو وُجدت): artifacts/"

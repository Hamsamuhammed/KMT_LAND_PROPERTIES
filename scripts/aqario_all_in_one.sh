#!/usr/bin/env bash
set -Eeuo pipefail

# =========================================================
# Aqario — ALL-IN-ONE: Clean + Fix + Install + Run (+Logs)
# خيارات:
#   --no-clean     : تخطي التنضيف
#   --api-only     : شغّل الـAPI فقط
#   --web-only     : شغّل الويب فقط
#   --prod         : تشغيل الويب إنتاج (build+start) بدل dev
#   --port 3005    : غيّر بورت الويب (افتراضي 3000)
#   --api-port 4100: غيّر بورت الـAPI (افتراضي 4000)
#   --logdir path  : مجلد حفظ السجلات (افتراضي logs/)
#   --no-husky     : تخطي إصلاح/تثبيت husky
# =========================================================

ROOT="$(pwd)"
DATE="$(date +%Y-%m-%d_%H-%M-%S)"
LOG_DIR="logs"
WEB_PORT=3000
API_PORT=4000
RUN_CLEAN=1
ONLY_API=0
ONLY_WEB=0
RUN_PROD=0
FIX_HUSKY=1

# -------- Parse args
while [[ $# -gt 0 ]]; do
  case "$1" in
    --no-clean) RUN_CLEAN=0; shift;;
    --api-only) ONLY_API=1; shift;;
    --web-only) ONLY_WEB=1; shift;;
    --prod)     RUN_PROD=1; shift;;
    --port)     WEB_PORT="${2:-3000}"; shift 2;;
    --api-port) API_PORT="${2:-4000}"; shift 2;;
    --logdir)   LOG_DIR="${2:-logs}"; shift 2;;
    --no-husky) FIX_HUSKY=0; shift;;
    *) echo "⚠️  خيار غير معروف: $1"; shift;;
  esac
done
if [[ $ONLY_API -eq 1 && $ONLY_WEB -eq 1 ]]; then
  echo "❌ مينفعش --api-only و --web-only معًا."; exit 1
fi

# -------- Helpers
hr(){ printf "\n%s\n" "────────────────────────────────────────────────────"; }
say(){ echo -e "$*"; }
ensure_dir(){ mkdir -p "$1" 2>/dev/null || true; }
logpath(){ echo "$LOG_DIR/$1-$DATE.log"; }

# -------- Pick package manager
PKG=""
if command -v pnpm >/dev/null 2>&1; then PKG="pnpm"
elif command -v npm  >/dev/null 2>&1; then PKG="npm"
elif command -v yarn >/dev/null 2>&1; then PKG="yarn"
else
  echo "❌ لازم pnpm أو npm أو yarn."; exit 1
fi

# -------- Detect dirs
detect_web(){ for d in "apps/web" "property-platform" "src/frontend" "frontend"; do [[ -f "$ROOT/$d/package.json" ]] && { echo "$d"; return; }; done; }
detect_api(){ for d in "services/api" "src/backend" "backend"; do [[ -f "$ROOT/$d/package.json" ]] && { echo "$d"; return; }; done; }
WEB_DIR="$(detect_web || true)"
API_DIR="$(detect_api || true)"

hr
say "🚀 Aqario — All-in-One"
say "📁 WEB: ${WEB_DIR:-none}"
say "📁 API: ${API_DIR:-none}"
say "🔌 Ports → Web:$WEB_PORT  API:$API_PORT"
say "📝 Logs → $LOG_DIR"
hr

# -------- Trap to cleanup children
PIDS=()
cleanup(){
  hr; say "🛑 إيقاف العمليات…"
  for p in "${PIDS[@]:-}"; do kill "$p" 2>/dev/null || true; done
}
trap cleanup EXIT

# -------- Step 0: Clean
if [[ $RUN_CLEAN -eq 1 ]]; then
  hr; say "🧹 تنظيف node_modules والمخرجات المؤقتة + السجلات القديمة…"
  rm -rf "$ROOT"/**/node_modules 2>/dev/null || true
  rm -rf "$ROOT"/**/.next "$ROOT"/**/dist "$ROOT"/**/build "$ROOT"/**/.turbo "$ROOT"/**/.cache 2>/dev/null || true
  find "$ROOT" -type f -name "*.log" -delete 2>/dev/null || true
  say "✅ Done."
else
  say "⏭️ تخطي التنضيف (--no-clean)."
fi

# -------- Step 1: Fix git index if corrupted
if [[ -d .git ]]; then
  if ! git status >/dev/null 2>&1; then
    hr; say "🔧 إصلاح git index التالف…"
    rm -f .git/index || true
    git reset >/dev/null 2>&1 || true
    say "✅ git index rebuilt."
  fi
fi

# -------- Step 2: Fix/Install husky (optional)
if [[ $FIX_HUSKY -eq 1 && -f "$ROOT/package.json" && "$(grep -c '"prepare": *"husky install"' package.json || true)" -gt 0 ]]; then
  hr; say "🔧 Husky prepare موجود — بنثبّت husky (لو مش متثبت)…"
  if ! command -v husky >/dev/null 2>&1; then
    case "$PKG" in
      npm)  npm  i -D husky >/dev/null 2>&1 || true;;
      pnpm) pnpm add -D husky >/dev/null 2>&1 || true;;
      yarn) yarn add -D husky >/dev/null 2>&1 || true;;
    esac
  fi
  npx husky install >/dev/null 2>&1 || true
else
  say "ℹ️ تخطّي husky (يا إمّا --no-husky أو مفيش prepare)."
fi

# -------- Step 3: .env bootstrap (ويب)
bootstrap_env(){
  local envfile="$1"
  if [[ ! -f "$envfile" ]]; then
    cat > "$envfile" <<EOF
NEXT_PUBLIC_API_URL=http://localhost:$API_PORT
HOST=0.0.0.0
PORT=$WEB_PORT
EOF
    say "🧾 أنشأت $envfile"
  fi
}

# -------- Step 4: API install + run
run_api_dev(){
  [[ -z "${API_DIR:-}" ]] && { say "⚠️ مفيش API"; return; }
  hr; say "📦 تثبيت تبعيات API → $API_DIR"
  pushd "$ROOT/$API_DIR" >/dev/null
  case "$PKG" in
    npm)  npm  i;;
    pnpm) pnpm i;;
    yarn) yarn;;
  esac
  ensure_dir "$LOG_DIR"
  local logfile; logfile="$(logpath api)"
  say "🚀 تشغيل API (dev) على :$API_PORT … (log → $logfile)"
  # نحاول scripts/ أو package.json أو fallback لملف index
  if jq -e '.scripts.dev' package.json >/dev/null 2>&1; then
    PORT=$API_PORT $PKG run dev >>"$logfile" 2>&1 & PIDS+=($!)
  elif jq -e '.scripts.start' package.json >/dev/null 2>&1; then
    PORT=$API_PORT $PKG run start >>"$logfile" 2>&1 & PIDS+=($!)
  else
    node dist/index.js >>"$logfile" 2>&1 || node src/index.js >>"$logfile" 2>&1 & PIDS+=($!)
  fi
  popd >/dev/null
}

# -------- Step 5: Web install + run (dev/prod)
run_web(){
  [[ -z "${WEB_DIR:-}" ]] && { say "⚠️ مفيش Web"; return; }
  hr; say "📦 تثبيت تبعيات Web → $WEB_DIR"
  pushd "$ROOT/$WEB_DIR" >/dev/null
  case "$PKG" in
    npm)  npm  i;;
    pnpm) pnpm i;;
    yarn) yarn;;
  esac

  bootstrap_env ".env.local"
  ensure_dir "$LOG_DIR"
  local logfile; logfile="$(logpath web)"
  if [[ $RUN_PROD -eq 1 ]]; then
    say "🏭 بناء + تشغيل إنتاج (Next start) على :$WEB_PORT … (log → $logfile)"
    if jq -e '.scripts.build' package.json >/dev/null 2>&1; then $PKG run build >>"$logfile" 2>&1; fi
    HOST=0.0.0.0 PORT=$WEB_PORT $PKG run start >>"$logfile" 2>&1 & PIDS+=($!)
  else
    say "🖥️ تشغيل تطوير (Next dev) على :$WEB_PORT … (log → $logfile)"
    # Workaround لبيئات مقيّدة (UserLAnd/Termux) لتفادي خطأ uv_interface_addresses
    HOST=0.0.0.0 PORT=$WEB_PORT NEXT_TELEMETRY_DISABLED=1 $PKG run dev >>"$logfile" 2>&1 & PIDS+=($!)
  fi
  popd >/dev/null
}

# -------- Step 6: Health checks (اختياري)
health_check(){
  hr; say "🩺 فحص سريع بعد 6 ثواني…"
  sleep 6
  if command -v curl >/dev/null 2>&1; then
    if curl -fsS "http://localhost:$API_PORT/api/health" >/dev/null 2>&1; then
      say "✅ API سليم: http://localhost:$API_PORT/api/health"
    else
      say "⚠️ API قد يكون شغال على Endpoints تانية أو لسه بيبني."
    fi
    if curl -fsS "http://localhost:$WEB_PORT" >/dev/null 2>&1; then
      say "✅ Web شغال:  http://localhost:$WEB_PORT"
    else
      say "⚠️ Web لسه بيبدأ/يبني — راجع اللوج."
    fi
  else
    say "ℹ️ curl مش متاح — تخطي الفحص."
  fi
}

# -------- Execute plan
ensure_dir "$LOG_DIR"
[[ $ONLY_WEB -eq 1 ]] && { run_web; health_check; hr; say "📝 Logs: $LOG_DIR"; wait; exit 0; }
[[ $ONLY_API -eq 1 ]] && { run_api_dev; health_check; hr; say "📝 Logs: $LOG_DIR"; wait; exit 0; }

# Both
run_api_dev
run_web
health_check

hr
say "✅ السيرفرات شغّالة."
say "🌐 Web: http://localhost:$WEB_PORT"
say "🔌 API: http://localhost:$API_PORT"
say "📝 Logs in: $LOG_DIR"
say "⛔ للإيقاف: kill ${PIDS[*]}"
wait

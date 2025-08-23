#!/usr/bin/env bash
# Aqario ULTIMATE PM2 Setup Script + Auto-Update (Git)
set -euo pipefail

ROOT="${HOME}/Aqario"
SCRIPT_DIR="${ROOT}/scripts"
SCRIPT_FILE="${SCRIPT_DIR}/pm2-setup.sh"
LOG_DIR="${ROOT}/logs"
SETUP_LOG="${LOG_DIR}/pm2-setup.log"
LOCK_FILE="${ROOT}/.pm2_setup.lock"

# Optional: غيّريه لو عندك ريبوزيتوري مختلف
GIT_REMOTE="${GIT_REMOTE:-https://github.com/Hamsamuhammed/Aqario.git}"
AUTO_UPDATE="${AUTO_UPDATE:-true}"   # true/false

mkdir -p "${LOG_DIR}" "${SCRIPT_DIR}"

ts(){ date +"%Y-%m-%d %H:%M:%S"; }
say(){ printf "%s %b\n" "$(ts)" "$*" | tee -a "${SETUP_LOG}"; }
pm2_exists(){ pm2 describe "$1" >/dev/null 2>&1; }
ensure_pm2(){ command -v pm2 >/dev/null 2>&1 || npm i -g pm2 >/dev/null 2>&1; }

curl_ok(){
  local url="$1"; local timeout="${2:-25}"; local t=0
  while [ "$t" -lt "$timeout" ]; do
    if curl -fsS --max-time 3 "$url" >/dev/null 2>&1; then return 0; fi
    sleep 1; t=$((t+1))
  done
  return 1
}

# ---------- Self-heal: تأكيد مكان السكربت + إزالة النسخ المكررة ----------
if [ "$(realpath "$0")" != "$(realpath "${SCRIPT_FILE}")" ]; then
  echo "⚠️ Running from non-official location: $0"
  echo "➡️ Copying this script to ${SCRIPT_FILE} ..."
  cp "$0" "${SCRIPT_FILE}"
  chmod +x "${SCRIPT_FILE}"
  echo "✅ Self-heal complete. Relaunching official script..."
  exec "${SCRIPT_FILE}" "$@"
fi

find "${ROOT}" -path "${SCRIPT_FILE}" -prune -o -name "pm2-setup.sh" -type f -print | while read -r f; do
  if [ "${f}" != "${SCRIPT_FILE}" ]; then
    echo "⚠️ Removing duplicate script: ${f}"
    rm -f "${f}"
  fi
done

# ---------- Lock: منع التشغيل المتوازي ----------
if [ -f "${LOCK_FILE}" ]; then
  say "⏳ Another run is in progress (lock: ${LOCK_FILE}). Exiting."
  exit 0
fi
trap 'rm -f "${LOCK_FILE}"' EXIT
echo $$ > "${LOCK_FILE}"

say "======================================"
say "   🚀 Aqario ULTIMATE PM2 Setup Script"
say "======================================"

ensure_pm2

# ---------- Auto-Update (Git) ----------
if [ "${AUTO_UPDATE}" = "true" ]; then
  if [ -d "${ROOT}/.git" ]; then
    say "🔄 Git repo detected. Fetching updates…"
    pushd "${ROOT}" >/dev/null

    # تأمين الريموت لو ناقص
    if ! git remote get-url origin >/dev/null 2>&1; then
      say "ℹ️ No 'origin' remote found. Setting origin to ${GIT_REMOTE}"
      git remote add origin "${GIT_REMOTE}" || true
    fi

    # معرفة الفرع الحالي (main/master fallback)
    BRANCH="$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo main)"
    if ! git rev-parse --verify --quiet "origin/${BRANCH}" >/dev/null; then
      BRANCH="main"
      git fetch origin main || true
      git branch --set-upstream-to=origin/main main 2>/dev/null || true
    fi

    # خدي هاش before، واعملي stash للتعديلات
    BEFORE_COMMIT="$(git rev-parse HEAD || true)"
    git fetch --all --prune
    CHANGES_LOCAL="$(git status --porcelain || true)"
    if [ -n "${CHANGES_LOCAL}" ]; then
      say "👜 Local changes detected. Stashing…"
      git stash push -u -m "pm2-setup-autostash-$(ts)" || true
    fi

    # حاول pull --rebase، ولو فشل اعملي reset آمن
    if git pull --rebase --autostash origin "${BRANCH}" ; then
      say "✅ Git updated via rebase."
    else
      say "⚠️ Rebase failed. Doing safe reset to origin/${BRANCH}."
      git reset --hard "origin/${BRANCH}" || true
    fi

    AFTER_COMMIT="$(git rev-parse HEAD || true)"
    if [ "${BEFORE_COMMIT}" != "${AFTER_COMMIT}" ]; then
      say "📦 Code changed (${BEFORE_COMMIT:0:7} -> ${AFTER_COMMIT:0:7}). Will re-install deps if needed."
      UPDATED_CODE="true"
    else
      UPDATED_CODE="false"
    fi

    popd >/dev/null
  else
    say "ℹ️ No Git repo found at ${ROOT}. Trying shallow clone…"
    mkdir -p "$(dirname "${ROOT}")"
    git clone --depth=1 "${GIT_REMOTE}" "${ROOT}" || say "⚠️ Clone failed (continuing with existing files if any)."
    UPDATED_CODE="true"
  fi
else
  say "⏭️ Auto-update disabled (AUTO_UPDATE=false)."
  UPDATED_CODE="false"
fi

# ---------- Detect services (FastAPI / Express) ----------
API_TYPE=""
# نمط monorepo: services/api (Express TS/JS) أو جذور بسيطة (server.js / app/main.py)
if [ -f "${ROOT}/app/main.py" ] || [ -f "${ROOT}/services/api/app/main.py" ]; then
  API_TYPE="fastapi"
  say "✅ Detected FastAPI"
fi
if [ -f "${ROOT}/server.js" ] || [ -f "${ROOT}/services/api/server.js" ]; then
  API_TYPE="${API_TYPE:+${API_TYPE}+}express"
  say "✅ Detected Express"
fi
if [ -z "${API_TYPE}" ]; then
  say "❌ No API found (need app/main.py or server.js in root or services/api)."
  exit 1
fi

# ---------- Reinstall deps if needed ----------
if [ "${UPDATED_CODE}" = "true" ]; then
  # Node (web + api)
  if [ -f "${ROOT}/services/web/package.json" ]; then
    say "📦 Installing Web deps (services/web)…"
    pushd "${ROOT}/services/web" >/dev/null
    # إن وُجد lock استخدمي ci وإلا npm i
    if [ -f package-lock.json ]; then npm ci || npm i; else npm i; fi
    popd >/dev/null
  fi
  if [ -f "${ROOT}/services/api/package.json" ]; then
    say "📦 Installing API deps (services/api)…"
    pushd "${ROOT}/services/api" >/dev/null
    if [ -f package-lock.json ]; then npm ci || npm i; else npm i; fi
    popd >/dev/null
  fi
  # Python (FastAPI)
  if [ -f "${ROOT}/requirements.txt" ]; then
    say "🐍 Installing Python deps (requirements.txt)…"
    pip install -r "${ROOT}/requirements.txt" || true
  fi
fi

# ---------- Start API ----------
say "[1/8] Starting API…"
if pm2_exists aqario-api; then
  pm2 restart aqario-api | tee -a "${SETUP_LOG}"
else
  # تفضيل المسارات: services/api ثم root
  if [[ "${API_TYPE}" == *"fastapi"* ]]; then
    if [ -f "${ROOT}/services/api/app/main.py" ]; then
      pm2 start uvicorn --name aqario-api --cwd "${ROOT}/services/api" -- \
        app.main:app --host 0.0.0.0 --port 4000 --reload | tee -a "${SETUP_LOG}"
    else
      pm2 start uvicorn --name aqario-api --cwd "${ROOT}" -- \
        app.main:app --host 0.0.0.0 --port 4000 --reload | tee -a "${SETUP_LOG}"
    fi
  else
    if [ -f "${ROOT}/services/api/server.js" ]; then
      pm2 start server.js --name aqario-api --cwd "${ROOT}/services/api" | tee -a "${SETUP_LOG}"
    else
      pm2 start server.js --name aqario-api --cwd "${ROOT}" | tee -a "${SETUP_LOG}"
    fi
  fi
fi

# ---------- Start WEB ----------
say "[2/8] Starting Web…"
if pm2_exists aqario-web; then
  pm2 restart aqario-web | tee -a "${SETUP_LOG}"
else
  WEB_CWD="${ROOT}/services/web"
  if [ -f "${WEB_CWD}/package.json" ]; then
    pm2 start npm --name aqario-web --cwd "${WEB_CWD}" -- run dev | tee -a "${SETUP_LOG}"
  else
    say "⚠️ services/web not found. Skipping Web."
  fi
fi

# ---------- pm2 save + startup ----------
say "[3/8] Saving PM2 process list…"
pm2 save --force | tee -a "${SETUP_LOG}"

say "[4/8] Enabling PM2 startup…"
pm2 startup | tee -a "${SETUP_LOG}"

# ---------- log rotation ----------
say "[5/8] Enabling PM2 logrotate…"
pm2 install pm2-logrotate || true
pm2 set pm2-logrotate:max_size 10M
pm2 set pm2-logrotate:retain 5
pm2 set pm2-logrotate:compress true
pm2 set pm2-logrotate:rotateInterval '0 0 * * *'

# ---------- crontab auto-resurrect ----------
say "[6/8] Adding crontab auto-resurrect…"
( crontab -l 2>/dev/null | grep -v "${SCRIPT_FILE}" ; echo "@reboot ${SCRIPT_FILE} >> ${SETUP_LOG} 2>&1" ) | crontab -

# ---------- Health Check ----------
say "[7/8] Health Check…"
API_OK=false; WEB_OK=false
if curl_ok "http://localhost:4000/api/health" 40; then API_OK=true; say "✅ API OK"; else say "❌ API FAIL"; fi
if [ -f "${ROOT}/services/web/package.json" ] && curl_ok "http://localhost:3000" 40; then WEB_OK=true; say "✅ WEB OK"; else say "ℹ️ Web skipped or FAIL"; fi

say "====== Smoke Summary ======"
$API_OK && say "API : OK" || say "API : FAIL"
$WEB_OK && say "WEB : OK" || say "WEB : FAIL"

# ---------- Final ----------
say "[8/8] Final PM2 Status:"
pm2 status | tee -a "${SETUP_LOG}"

say "======================================"
say "   ✅ Finished (API=${API_TYPE})"
say "   📜 Logs: ${SETUP_LOG}"
say "   🔧 Use: pm2 status | pm2 logs aqario-api | pm2 logs aqario-web"
say "======================================"

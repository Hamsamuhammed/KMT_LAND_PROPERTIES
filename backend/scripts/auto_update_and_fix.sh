#!/usr/bin/env bash
set -euo pipefail

# اسحب آخر نسخة من جيت (اختياري)
cd "$HOME/KMT_LAND_PROPERTIES"
git pull origin main || true

# رفع حدّ inotify لو مدعوم
if command -v sysctl &>/dev/null; then
  sudo sysctl fs.inotify.max_user_watches=524288
fi

# أوقف أي uvicorn شغّال
pkill -f "uvicorn.*8001" || true

# شغّل uvicorn من مجلد backend
cd backend
uvicorn main:app \
  --reload \
  --host 0.0.0.0 \
  --port 8001 \
  --reload-exclude ../frontend \
  --reload-exclude node_modules \
  --reload-exclude .next &

# رجع للمجلد الأصلي
cd ..

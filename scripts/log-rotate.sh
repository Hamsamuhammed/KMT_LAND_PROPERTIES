#!/bin/bash
set -euo pipefail

LOG_DIR="$HOME/Aqario/logs"
PM2_LOG_DIR="$HOME/.pm2/logs"
MAX_SIZE=$((5 * 1024 * 1024)) # 5MB
MAX_KEEP=5

mkdir -p "$LOG_DIR"

rotate_one() {
  local file="$1"
  [ -f "$file" ] || return 0
  local size
  size=$(stat -c%s "$file" 2>/dev/null || echo 0)
  if [ "$size" -ge "$MAX_SIZE" ]; then
    # Shift old files
    for ((i=MAX_KEEP-1; i>=1; i--)); do
      if [ -f "${file}.${i}" ]; then
        mv -f "${file}.${i}" "${file}.$((i+1))"
      fi
    done
    if [ -f "${file}" ]; then
      mv -f "${file}" "${file}.1"
      : > "${file}"
    fi
  fi
}

# Rotate Aqario setup/health logs
rotate_one "$LOG_DIR/pm2-setup.log"
rotate_one "$LOG_DIR/pm2-health.log"

# Rotate PM2 logs (out/error لكل التطبيقات)
if [ -d "$PM2_LOG_DIR" ]; then
  for f in "$PM2_LOG_DIR"/*.log; do
    rotate_one "$f"
  done
fi

# Optional: امسح الملفات اللي تعدّت أجيال الحفظ
cleanup_dir() {
  local dir="$1"
  find "$dir" -type f -name "*.log.*" -printf "%f\n" | \
  sed -E 's/.*\.log\.([0-9]+)$/\1/' | sort -nr | awk -v keep="$MAX_KEEP" 'NR>keep'
}
# مش هنمسح هنا علشان الأمان؛ لو عايزة مسح القديم فعّلي السطور دي:
# for f in "$LOG_DIR"/*.log; do :; done
# for f in "$PM2_LOG_DIR"/*.log; do :; done

echo "[✓] Log rotation done at $(date)"

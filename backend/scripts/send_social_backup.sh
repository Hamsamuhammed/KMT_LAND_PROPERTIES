#!/bin/bash
set -euo pipefail

FILE="$1"
BOT_TOKEN="7936054175:AAFPjef78w15gGiud4p4YKw7K1kMiQcACyM"
CHAT_ID="ضع_هنا_chat_id_الخاص_بك"

if [[ -f "$FILE" ]]; then
    curl -F document=@"$FILE" "https://api.telegram.org/bot$BOT_TOKEN/sendDocument?chat_id=$CHAT_ID&caption=KMT+Land+Backup"
    echo "[TG] Backup sent to Telegram."
else
    echo "[TG] File not found: $FILE"
    exit 1
fi

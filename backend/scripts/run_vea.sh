#!/bin/bash

PROJECT_DIR="KMT_LAND_PROPERTIES_property"
PORT=8001
BACKUP_FILE="backup_$(date +%Y%m%d_%H%M%S).zip"

echo "🧼 Cleaning __pycache__ and .pyc files..."
find $PROJECT_DIR -type d -name "__pycache__" -exec rm -r {} + 2>/dev/null
find $PROJECT_DIR -type f -name "*.pyc" -delete

echo "🗂️ Creating project backup: $BACKUP_FILE"
zip -r $BACKUP_FILE $PROJECT_DIR > /dev/null 2>&1
echo "✅ Backup created."

echo "🔍 Checking port $PORT..."
PID=$(python3 -c "import socket, psutil; 
for p in psutil.process_iter(['pid', 'connections']):
    for c in p.info['connections']:
        if c.status == 'LISTEN' and c.laddr.port == $PORT:
            print(p.info['pid'])" 2>/dev/null)

if [ -n "$PID" ]; then
    echo "🛑 Found process $PID using port $PORT. Killing it..."
    kill -9 $PID
    echo "✅ Killed process $PID."
else
    echo "✅ Port $PORT is free."
fi

echo "🚀 Launching Uvicorn server on port $PORT..."
uvicorn app.main:app --host 0.0.0.0 --port $PORT --reload &

sleep 2
echo "🌍 Access your app here:"
echo "🔗 http://localhost:$PORT"
ip=$(hostname -I | awk '{print $1}')
echo "🔗 http://$ip:$PORT"

#!/usr/bin/env bash
find . -type d -name "node_modules" -exec rm -rf {} +
find . -type f -name "package-lock.json" -delete
find . -type f -name "yarn.lock" -delete
find . -type d -empty -delete
find . -type f -size 0 -delete
pip install --upgrade pip
if [ -f backend/requirements.txt ]; then pip install --upgrade -r backend/requirements.txt; fi
if [ -f frontend/package.json ]; then cd frontend && npm install && cd ..; fi
chmod -R u+rwX .
echo "[OK] Everything cleaned & fixed!"

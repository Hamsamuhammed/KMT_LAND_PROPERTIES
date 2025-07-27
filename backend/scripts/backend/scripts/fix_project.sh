#!/usr/bin/env bash
find ./frontend -type d -name "node_modules" -exec rm -rf {} +
find ./frontend -type f -name "package-lock.json" -delete
find ./frontend -type f -name "yarn.lock" -delete
pip install --upgrade pip
if [ -f backend/requirements.txt ]; then pip install --upgrade -r backend/requirements.txt; fi
if [ -f frontend/package.json ]; then cd frontend && npm install && cd ..; fi
echo "[OK] Project fixed & dependencies updated."

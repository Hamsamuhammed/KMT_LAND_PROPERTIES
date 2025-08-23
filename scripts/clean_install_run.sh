#!/bin/bash
set -e
echo "[*] Root: $(pwd)"
echo "[*] Cleaning old modules..."
rm -rf api/node_modules web/node_modules api/package-lock.json web/package-lock.json
echo "[*] Installing API..."
cd api && npm install && cd ..
echo "[*] Installing Web..."
cd web && npm install && cd ..
echo "[*] Running both (API:4000, Web:3000)..."
( cd api && npm start & )
( cd web && npm run dev & )
wait

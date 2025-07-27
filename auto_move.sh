#!/bin/bash

# تأكدي من وجود المجلدات
mkdir -p frontend
mkdir -p backend/app
mkdir -p backend/static/policies

# نقل ملفات الفرونت اند
mv package.json frontend/ 2>/dev/null
mv README.md frontend/ 2>/dev/null
mv next.config.js frontend/ 2>/dev/null
mv -t frontend/ src/ public/ 2>/dev/null

# نقل ملفات الباك اند
mv main.py backend/app/ 2>/dev/null
mv -t backend/app/ models/ schemas/ crud/ routers/ db/ utils/ services/ dashboard/ 2>/dev/null
mv requirements.txt backend/ 2>/dev/null
mv README_backend.md backend/ 2>/dev/null

# نقل السياسات
mv privacy_policy.txt backend/static/policies/ 2>/dev/null
mv terms_of_use.txt backend/static/policies/ 2>/dev/null

echo "تم النقل والتنظيم تلقائيًا! ✔️"

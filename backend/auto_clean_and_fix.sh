#!/bin/bash
# Script: auto_clean_and_fix.sh
# Usage: bash auto_clean_and_fix.sh

echo "🚀 بدء تنظيف وتصليح المشروع تلقائيًا..."

# 1. إزالة الملفات ذات الأسماء الغريبة
find . -type f -name "*’*" -exec rm -v {} \;
find . -type f -name "*‘*" -exec rm -v {} \;
find . -type f -name "*“*" -exec rm -v {} \;
find . -type f -name "*”*" -exec rm -v {} \;
find . -type f -name "*’*" -exec rm -v {} \;
find . -type f -name "*\ *" -exec rm -v {} \;

# 2. إزالة ملفات pyc و __pycache__
find . -name "*.pyc" -delete
find . -type d -name "__pycache__" -exec rm -rf {} +

# 3. إنشاء __init__.py لو مش موجود
for d in backend/app backend/app/routers backend/app/models backend/app/schemas backend/app/utils; do
  if [ ! -f "$d/__init__.py" ]; then
    touch "$d/__init__.py"
    echo "✔️ تم إنشاء $d/__init__.py"
  fi
done

# 4. إصلاح صلاحيات الملفات
chmod +x *.sh
chmod +x backend/*.sh
chmod +x backend/app/*.sh

# 5. إعادة ترتيب ملفات الشل & إزالة أية مشاكل في الترميز
dos2unix *.sh 2>/dev/null
dos2unix backend/*.sh 2>/dev/null
dos2unix backend/app/*.sh 2>/dev/null

# 6. (اختياري) عمل Lint لكل بايثون
if command -v black &> /dev/null; then
    black backend/app/
fi

echo "✅ تم التنظيف والتصليح التلقائي! كل حاجة تمام."

#!/bin/bash
# scripts/intl_models_session.sh
# سكريبت تهيئة ومزامنة جميع الموديلات في مشروع KMT LAND PROPERTIES_PROPERTY تلقائيًا

set -e
PROJECT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )/.." && pwd )"
cd "$PROJECT_DIR"

echo "[KMT LAND PROPERTIES_PROPERTY] تهيئة البيئة الافتراضية ..."
source venv/bin/activate

echo "[KMT LAND PROPERTIES_PROPERTY] تثبيت الحزم المطلوبة ..."
pip install --upgrade pip
pip install -r requirements.txt

echo "[KMT LAND PROPERTIES_PROPERTY] تهيئة قاعدة البيانات ..."
python3 -c "from app.database import Base, engine; Base.metadata.create_all(bind=engine)"
echo "[KMT LAND PROPERTIES_PROPERTY] كل الجداول والموديلات جاهزة."

echo "[KMT LAND PROPERTIES_PROPERTY] يمكنك الآن تشغيل السيرفر: uvicorn app.main:app --reload"
exit 0

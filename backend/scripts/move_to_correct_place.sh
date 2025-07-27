#!/bin/bash

# المجلدات الأساسية
mkdir -p backend/app/routers
mkdir -p backend/app/schemas
mkdir -p backend/app/models
mkdir -p backend/app/crud
mkdir -p backend/app/utils
mkdir -p backend/app/integrations
mkdir -p backend/app/services
mkdir -p backend/static/policies
mkdir -p frontend/src/app
mkdir -p frontend/src/components

# امثلة نقل الملفات لو اتكتبت بالغلط في الجذر
find . -maxdepth 1 -type f -name "import_export.py" -exec mv {} backend/app/routers/ \;
find . -maxdepth 1 -type f -name "google_sheets.py" -exec mv {} backend/app/integrations/ \;
find . -maxdepth 1 -type f -name "olx.py" -exec mv {} backend/app/integrations/ \;
find . -maxdepth 1 -type f -name "terms_of_use.txt" -exec mv {} backend/static/policies/ \;
find . -maxdepth 1 -type f -name "privacy_policy.txt" -exec mv {} backend/static/policies/ \;
find . -maxdepth 1 -type f -name "README.md" -exec mv {} frontend/ \;
find . -maxdepth 1 -type f -name "package.json" -exec mv {} frontend/ \;

# تقدر تزودي أوامر تانية لو في ملفات معينة كتير بتكرر
echo "تم نقل كل الملفات لمكانها الصح تلقائيًا!"

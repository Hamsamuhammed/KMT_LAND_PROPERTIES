#!/bin/bash
mkdir -p backend/static/policies
mkdir -p backend/app/integrations
mkdir -p backend/app/routers
mkdir -p backend/app/schemas
mkdir -p backend/app/models
mkdir -p backend/app/crud
mkdir -p backend/app/utils
mkdir -p frontend/src/app
mkdir -p frontend/src/components

# نقل الملفات لو كانت في الجذر
[ -f terms_of_use.txt ] && mv terms_of_use.txt backend/static/policies/terms_of_use.txt
[ -f privacy_policy.txt ] && mv privacy_policy.txt backend/static/policies/privacy_policy.txt
[ -f google_sheets.py ] && mv google_sheets.py backend/app/integrations/google_sheets.py
[ -f olx.py ] && mv olx.py backend/app/integrations/olx.py
[ -f import_export.py ] && mv import_export.py backend/app/routers/import_export.py
[ -f README.md ] && mv README.md frontend/README.md
[ -f package.json ] && mv package.json frontend/package.json

echo "All files moved to their correct places!"

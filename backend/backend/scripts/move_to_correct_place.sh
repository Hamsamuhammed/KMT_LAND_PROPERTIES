#!/bin/bash
# سكربت لنقل الملفات لمكانها الصحيح إذا نسختهم بالخطأ
# مثال: bash backend/scripts/move_to_correct_place.sh

mv ~/Downloads/PropertyForm.js backend/app/components/PropertyForm.js
mv ~/Downloads/Sidebar.js backend/app/components/Sidebar.js

echo "✅ تم النقل!"

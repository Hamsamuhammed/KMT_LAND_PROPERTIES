#!/bin/bash

# سكربت ذكي لنقل وتنظيم كل الملفات تلقائيًا داخل مشروعك

# التأكد من وجود المجلدات المستهدفة
mkdir -p backend/app/dashboard backend/scripts backend/app/services backend/app/routers backend/app/static/policies backend/app/utils backend/app/ai backend/app/models backend/app/db backend/app/integrations backend/app/maintenance backend/app/crud backend/app/schemas frontend/src/app frontend/src/components frontend/src/pages

# array للملفات: [file_path destination_folder]
declare -A files=(
  [dashboard/main_dashboard.py]=backend/app/dashboard/
  [scripts/backup.sh]=backend/scripts/
  [app/services/backup_service.py]=backend/app/services/
  [app/dashboard/analytics.py]=backend/app/dashboard/
  [app/routers/policy.py]=backend/app/routers/
  [app/static/policies/copyright_notice.txt]=backend/app/static/policies/
  [app/utils/translation.py]=backend/app/utils/
  [app/utils/ownership_protection.py]=backend/app/utils/
  [app/ai/lead_scoring.py]=backend/app/ai/
  [app/utils/ai_marketing_engine.py]=backend/app/utils/
  [app/services/social_publisher.py]=backend/app/services/
  [app/utils/ai_advanced_search.py]=backend/app/utils/
  [src/components/PropertyForm.js]=frontend/src/components/
  [src/components/Sidebar.js]=frontend/src/components/
  [src/app/add/page.js]=frontend/src/app/add/
  [src/app/page.js]=frontend/src/app/
  [app/static/policies/privacy_policy.txt]=backend/app/static/policies/
  [src/app/layout.js]=frontend/src/app/
  [app/static/policies/terms_of_use.txt]=backend/app/static/policies/
  [app/static/payments_db.json]=backend/app/static/
  [app/services/payment_service.py]=backend/app/services/
  [app/maintenance/auto_fix.py]=backend/app/maintenance/
  [app/utils/dashboard_stats.py]=backend/app/utils/
  [app/routers/webhook.py]=backend/app/routers/
  [app/routers/ai.py]=backend/app/routers/
  [scripts/move_to_correct_place.sh]=backend/scripts/
  [app/utils/auto_publish.py]=backend/app/utils/
  [app/utils/google_drive_backup.py]=backend/app/utils/
  [app/utils/ai_chat.py]=backend/app/utils/
  [app/models/user.py]=backend/app/models/
  [app/db/base_class.py]=backend/app/db/
  [app/main.py]=backend/app/
  [app/integrations/telegram_bot.py]=backend/app/integrations/
  [app/maintenance/auto_fix.py]=backend/app/maintenance/
  [app/dashboard/admin_panel.py]=backend/app/dashboard/
  [app/integrations/olx.py]=backend/app/integrations/
  [app/integrations/facebook.py]=backend/app/integrations/
  [app/utils/security.py]=backend/app/utils/
  [app/ai/ads_manager.py]=backend/app/ai/
  [app/ai/ai_marketing.py]=backend/app/ai/
  [app/crud/property.py]=backend/app/crud/
  [src/pages/admin.tsx]=frontend/src/pages/
  [app/integrations/social.py]=backend/app/integrations/
  [src/pages/index.tsx]=frontend/src/pages/
  [scripts/auto_fix.sh]=backend/scripts/
  [scripts/backup_db.sh]=backend/scripts/
  [app/services/analytics.py]=backend/app/services/
  [app/routers/analytics.py]=backend/app/routers/
  [app/maintenance/tasks.py]=backend/app/maintenance/
  [app/routers/maintenance.py]=backend/app/routers/
  [app/services/media.py]=backend/app/services/
  [app/routers/media.py]=backend/app/routers/
  [app/ai/chat.py]=backend/app/ai/
  [package.json]=frontend/
  [app/dashboard/admin.py]=backend/app/dashboard/
  [app/dashboard/init.py]=backend/app/dashboard/
  [app/routers/import_export.py]=backend/app/routers/
  [app/integrations/google_sheets.py]=backend/app/integrations/
  [static/policies/privacy_policy.txt]=backend/app/static/policies/
  [static/policies/terms_of_use.txt]=backend/app/static/policies/
  [requirements.txt]=backend/
  [app/utils/security.py]=backend/app/utils/
  [app/db/session.py]=backend/app/db/
  [app/db/base.py]=backend/app/db/
  [app/routers/property.py]=backend/app/routers/
  [app/routers/user.py]=backend/app/routers/
  [app/crud/user.py]=backend/app/crud/
  [app/schemas/property.py]=backend/app/schemas/
  [app/schemas/user.py]=backend/app/schemas/
  [app/models/property.py]=backend/app/models/
  [app/init.py]=backend/app/
  [move_to_correct_place.sh]=backend/scripts/
  [frontend/postcss.config.js]=frontend/
  [frontend/tailwind.config.js]=frontend/
  [frontend/next.config.js]=frontend/
  [frontend/package.json]=frontend/
  [frontend/README.md]=frontend/
  [app/db/create_tables.py]=backend/app/db/
)

for file in "${!files[@]}"; do
  if [ -f "$file" ]; then
    dest="${files[$file]}"
    mkdir -p "$dest"
    mv "$file" "$dest"
    echo "✔ نقل $file إلى $dest"
  else
    echo "⚠ الملف $file غير موجود حالياً (تأكد لو ناقص)"
  fi
done

echo -e "\n--- انتهى النقل والتنظيم تلقائياً ---"

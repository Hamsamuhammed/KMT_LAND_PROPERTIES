import os

required = [
    "backend/utils/security.py", "backend/utils/speech_recognition.py", "backend/utils/translation.py",
    "backend/utils/auto_publish.py", "backend/utils/ai_competitor_analysis.py", "backend/utils/theme_config.py",
    "backend/utils/areas.py", "backend/utils/ai_suggestions.py", "backend/utils/offers.py",
    "backend/utils/marketing_post.py", "backend/utils/ai_marketing_copy.py", "backend/utils/backup.py",
    "backend/utils/dashboard_stats.py", "backend/utils/telegram_bot.py", "backend/utils/projects.py",
    "backend/utils/ai_chat.py", "backend/utils/pdf_report.py", "backend/utils/upload_image.py",
    "backend/utils/ai_auto_summary.py", "backend/utils/google_sheets.py", "backend/app.py", "backend/api.py"
]
missing = [f for f in required if not os.path.isfile(f)]
if missing:
    print("❌ ملفات ناقصة:", *missing, sep="\n- ")
else:
    print("✅ كل الملفات المطلوبة موجودة وجاهزة!")

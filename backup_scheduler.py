import schedule
import time
import subprocess

def run_backup():
    subprocess.run(["python", "backup.py"])  # السكربت الأساسي بتاع النسخ الاحتياطي

# الجدولة – كل يوم الساعة 12 منتصف الليل
schedule.every().day.at("00:00").do(run_backup)

print("⏰ Running Backup Scheduler...")

while True:
    schedule.run_pending()
    time.sleep(60)

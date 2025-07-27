from apscheduler.schedulers.background import BackgroundScheduler
from app.utils.backup import auto_backup

scheduler = BackgroundScheduler()
scheduler.add_job(auto_backup, "interval", hours=24)
scheduler.start()

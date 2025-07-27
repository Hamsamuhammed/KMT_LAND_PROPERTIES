import os
import shutil
from datetime import datetime

BACKUP_DIR = "backup"
DB_FILE = "backend/app/kmt_land_properties.db"

def backup():
    if not os.path.exists(BACKUP_DIR):
        os.makedirs(BACKUP_DIR)
    backup_path = os.path.join(BACKUP_DIR, f"backup_{datetime.now().strftime('%Y%m%d_%H%M%S')}.db")
    shutil.copy(DB_FILE, backup_path)
    print(f"Backup created: {backup_path}")

if __name__ == "__main__":
    backup()

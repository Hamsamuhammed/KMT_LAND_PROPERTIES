import shutil
from datetime import datetime

def backup_database(db_path="backend/app/KMT_LAND_PROPERTIES.db"):
    dest = f"backend/backups/backup_{datetime.now().strftime('%Y-%m-%d_%H-%M')}.db"
    shutil.copy(db_path, dest)
    return dest

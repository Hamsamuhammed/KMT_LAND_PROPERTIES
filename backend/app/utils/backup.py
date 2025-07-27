import shutil
from datetime import datetime

def auto_backup():
    dt = datetime.now().strftime('%Y-%m-%d_%H-%M-%S')
    src = "./KMT_LAND_PROPERTIES.db"
    dst = f"./backups/backup_{dt}.db"
    shutil.copy(src, dst)
    return {"msg": f"Backup created: {dst}"}

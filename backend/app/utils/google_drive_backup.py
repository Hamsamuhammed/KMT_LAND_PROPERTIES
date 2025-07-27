import os
from pydrive.auth import GoogleAuth
from pydrive.drive import GoogleDrive

def upload_backup(file_path):
    gauth = GoogleAuth()
    gauth.LocalWebserverAuth()
    drive = GoogleDrive(gauth)
    file1 = drive.CreateFile({'title': os.path.basename(file_path)})
    file1.SetContentFile(file_path)
    file1.Upload()
    return {"msg": f"Backup uploaded to Google Drive: {file_path}"}

import os
from google.oauth2.service_account import Credentials
from googleapiclient.discovery import build
from googleapiclient.http import MediaFileUpload

# تعديل المسار حسب اسم ملف الخدمة من جوجل
SERVICE_ACCOUNT_FILE = 'credentials.json'
FOLDER_ID = os.environ.get('GOOGLE_DRIVE_FOLDER_ID')

creds = Credentials.from_service_account_file(SERVICE_ACCOUNT_FILE, scopes=['https://www.googleapis.com/auth/drive.file'])
service = build('drive', 'v3', credentials=creds)

def upload_file(file_path):
    file_metadata = {'name': os.path.basename(file_path), 'parents': [FOLDER_ID]}
    media = MediaFileUpload(file_path, resumable=True)
    file = service.files().create(body=file_metadata, media_body=media, fields='id').execute()
    print('Backup uploaded, file ID:', file.get('id'))

if __name__ == "__main__":
    upload_file('KMT_LAND_PROPERTIES.db')  # أو أي اسم ملف الباكاب/الداتا بيز

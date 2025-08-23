import os
from dotenv import load_dotenv
from google.oauth2.credentials import Credentials
from googleapiclient.discovery import build
from googleapiclient.http import MediaFileUpload, MediaIoBaseDownload

load_dotenv()
CLIENT_ID = os.getenv("GOOGLE_DRIVE_CLIENT_ID")
CLIENT_SECRET = os.getenv("GOOGLE_DRIVE_CLIENT_SECRET")
REFRESH_TOKEN = os.getenv("GOOGLE_DRIVE_REFRESH_TOKEN")
TOKEN_URI = "https://oauth2.googleapis.com/token"

# تهيئة Credentials
creds = Credentials(
    None,
    refresh_token=REFRESH_TOKEN,
    client_id=CLIENT_ID,
    client_secret=CLIENT_SECRET,
    token_uri=TOKEN_URI,
)

drive_service = build('drive', 'v3', credentials=creds)

def upload_file(file_path, folder_id=None):
    file_metadata = {"name": os.path.basename(file_path)}
    if folder_id:
        file_metadata["parents"] = [folder_id]
    media = MediaFileUpload(file_path, resumable=True)
    file = drive_service.files().create(body=file_metadata, media_body=media, fields="id").execute()
    print(f"File uploaded successfully: {file.get('id')}")
    return file.get('id')

def download_file(file_id, dest_path):
    request = drive_service.files().get_media(fileId=file_id)
    with open(dest_path, 'wb') as fh:
        downloader = MediaIoBaseDownload(fh, request)
        done = False
        while not done:
            status, done = downloader.next_chunk()
            print(f"Download {int(status.progress() * 100)}%.")
    print(f"File downloaded to {dest_path}")

if __name__ == "__main__":
    import sys
    if len(sys.argv) < 3:
        print("Usage: python3 google_drive_uploader.py upload|download <file_path or file_id> [dest_path or folder_id]")
        exit(1)
    action = sys.argv[1]
    if action == "upload":
        file_path = sys.argv[2]
        folder_id = sys.argv[3] if len(sys.argv) > 3 else None
        upload_file(file_path, folder_id)
    elif action == "download":
        file_id = sys.argv[2]
        dest_path = sys.argv[3] if len(sys.argv) > 3 else "downloaded_file"
        download_file(file_id, dest_path)
    else:
        print("Action must be upload or download")

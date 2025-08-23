import os
from dotenv import load_dotenv
import gspread
from google.oauth2.service_account import Credentials

load_dotenv()
SERVICE_ACCOUNT_FILE = os.getenv("GOOGLE_SERVICE_ACCOUNT_FILE")
SHEET_ID = os.getenv("GOOGLE_SHEETS_ID")

creds = Credentials.from_service_account_file(SERVICE_ACCOUNT_FILE, scopes=[
    "https://www.googleapis.com/auth/spreadsheets",
    "https://www.googleapis.com/auth/drive"
])
gc = gspread.authorize(creds)
sh = gc.open_by_key(SHEET_ID)
worksheet = sh.sheet1

def read_all():
    records = worksheet.get_all_records()
    print(records)

def add_row(row):
    worksheet.append_row(row)
    print("Row added!")

if __name__ == "__main__":
    import sys
    if sys.argv[1] == "read":
        read_all()
    elif sys.argv[1] == "add":
        row = sys.argv[2:]
        add_row(row)

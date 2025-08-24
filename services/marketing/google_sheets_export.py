"""
Download leads from Google Sheets into exports/google_sheets_export.csv
Env: SHEET_ID, SHEET_TAB, GOOGLE_APPLICATION_CREDENTIALS
"""
import os, csv, sys
import gspread
from google.oauth2.service_account import Credentials

HEADERS = ["name","phone","email","city","country"]

def main():
    sheet_id = os.environ.get("SHEET_ID")
    sheet_tab = os.environ.get("SHEET_TAB","Leads")
    creds_path = os.environ.get("GOOGLE_APPLICATION_CREDENTIALS")
    if not sheet_id or not creds_path or not os.path.exists(creds_path):
        print("ERROR: missing SHEET_ID or GOOGLE_APPLICATION_CREDENTIALS", file=sys.stderr); sys.exit(2)

    creds = Credentials.from_service_account_file(creds_path, scopes=[
        "https://www.googleapis.com/auth/spreadsheets",
        "https://www.googleapis.com/auth/drive",
    ])
    gc = gspread.authorize(creds)
    ws = gc.open_by_key(sheet_id).worksheet(sheet_tab)

    rows = ws.get_all_values()
    if not rows: rows = [HEADERS]
    out_path = "exports/google_sheets_export.csv"
    with open(out_path, "w", newline="", encoding="utf-8") as f:
        writer = csv.writer(f)
        for r in rows: writer.writerow(r)

    print(f"Exported: {out_path}")
    sys.exit(0)

if __name__=="__main__": main()

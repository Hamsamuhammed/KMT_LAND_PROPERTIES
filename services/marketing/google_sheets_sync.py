"""
Google Sheets sync using a Service Account.
- يقرأ CSV جاهز (exports/retargeting.csv أو facebook_custom_audience.csv أو snapchat_custom_audience.csv)
- يفتح الجدول بالـ SHEET_ID ويرفع الصفوف في التاب SHEET_TAB
- Service Account credentials: GOOGLE_APPLICATION_CREDENTIALS (مسار ملف JSON)
Headers: name,phone,email,city,country
"""
import os, csv, sys
from pathlib import Path
from typing import List, Dict

# pip install gspread google-auth
import gspread
from google.oauth2.service_account import Credentials

HEADERS = ["name","phone","email","city","country"]

def read_csv_candidates() -> List[Dict]:
    """يحاول يقرأ من واحد من ملفات CSV المعروفة، وإلا يرجّع ديمو"""
    candidates = [
        "exports/retargeting.csv",
        "exports/facebook_custom_audience.csv",
        "exports/snapchat_custom_audience.csv",
    ]
    for p in candidates:
        f = Path(p)
        if f.exists() and f.is_file():
            with f.open("r", encoding="utf-8") as r:
                reader = csv.DictReader(r)
                data = []
                for row in reader:
                    data.append({
                        "name":  (row.get("name") or "").strip(),
                        "phone": (row.get("phone") or "").strip(),
                        "email": (row.get("email") or "").strip(),
                        "city":  (row.get("city") or "").strip(),
                        "country": (row.get("country") or "").strip(),
                    })
                return data
    # Demo fallback
    return [
        {"name":"Demo User","phone":"+201234567890","email":"demo@example.com","city":"Cairo","country":"EG"},
    ]

def main():
    sheet_id = os.environ.get("SHEET_ID", "").strip()
    sheet_tab = os.environ.get("SHEET_TAB", "Leads").strip() or "Leads"
    creds_path = os.environ.get("GOOGLE_APPLICATION_CREDENTIALS", "").strip()

    if not sheet_id:
        print("ERROR: SHEET_ID missing", file=sys.stderr); sys.exit(2)
    if not creds_path or not os.path.exists(creds_path):
        print("ERROR: GOOGLE_APPLICATION_CREDENTIALS missing or not found", file=sys.stderr); sys.exit(2)

    scopes = [
        "https://www.googleapis.com/auth/spreadsheets",
        "https://www.googleapis.com/auth/drive",
    ]
    creds = Credentials.from_service_account_file(creds_path, scopes=scopes)
    gc = gspread.authorize(creds)

    sh = gc.open_by_key(sheet_id)
    try:
        ws = sh.worksheet(sheet_tab)
    except gspread.exceptions.WorksheetNotFound:
        ws = sh.add_worksheet(title=sheet_tab, rows="1000", cols=str(len(HEADERS)))
        ws.append_row(HEADERS)

    # تأكيد وجود الهيدر
    try:
        first_row = ws.row_values(1)
    except Exception:
        first_row = []
    if [h.lower() for h in first_row] != HEADERS:
        # لو التاب فاضي/مختلف، نكتب الهيدر من جديد
        ws.clear()
        ws.append_row(HEADERS)

    leads = read_csv_candidates()
    rows = [[l.get(h,"") for h in HEADERS] for l in leads]
    if rows:
        ws.append_rows(rows, value_input_option="USER_ENTERED")

    print(f"OK: appended={len(rows)} tab={sheet_tab}")
    print(f"SHEET_URL: https://docs.google.com/spreadsheets/d/{sheet_id}/edit")
    sys.exit(0)

if __name__ == "__main__":
    main()

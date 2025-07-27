import gspread

def get_google_sheets_data(sheet_url, creds_json):
    gc = gspread.service_account(filename=creds_json)
    sh = gc.open_by_url(sheet_url)
    worksheet = sh.sheet1
    return worksheet.get_all_records()

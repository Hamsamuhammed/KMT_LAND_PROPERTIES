# Example for Google Sheets integration
import gspread
from oauth2client.service_account import ServiceAccountCredentials

def connect_to_google_sheets(json_keyfile, sheet_name):
    scope = ['https://spreadsheets.google.com/feeds', 'https://www.googleapis.com/auth/drive']
    creds = ServiceAccountCredentials.from_json_keyfile_name(json_keyfile, scope)
    client = gspread.authorize(creds)
    sheet = client.open(sheet_name).sheet1
    return sheet

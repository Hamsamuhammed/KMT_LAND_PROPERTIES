# backend/scripts/test_telegram.py
import requests
import os

TOKEN = os.getenv("TELEGRAM_BOT_TOKEN", "هنا_التوكن_بتاعك")
CHAT_ID = os.getenv("TELEGRAM_CHAT_ID", "هنا_Chat_ID_بتاعك")
MESSAGE = "✅ بوت KMT Land جاهز 🎉"

url = f"https://api.telegram.org/bot{TOKEN}/sendMessage"
params = {"chat_id": CHAT_ID, "text": MESSAGE}

response = requests.get(url, params=params)
print(response.json())

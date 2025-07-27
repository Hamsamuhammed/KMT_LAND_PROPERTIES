# scripts/telegram_publisher.py
"""
سكربت نشر تلقائي للعقارات أو الرسائل على قناة/جروب Telegram عبر Bot
- يدعم الصور والنصوص والجدولة البسيطة
"""

import os
import requests
from time import sleep

TELEGRAM_BOT_TOKEN = os.getenv("TELEGRAM_BOT_TOKEN", "TOKEN_HERE")
TELEGRAM_CHAT_ID = os.getenv("TELEGRAM_CHAT_ID", "CHAT_ID_HERE")
API_URL = os.getenv("AREVA_API_URL", "http://localhost:8000")

def send_message(text):
    url = f"https://api.telegram.org/bot{TELEGRAM_BOT_TOKEN}/sendMessage"
    payload = {"chat_id": TELEGRAM_CHAT_ID, "text": text, "parse_mode": "HTML"}
    requests.post(url, data=payload)

def send_photo(photo_path, caption=""):
    url = f"https://api.telegram.org/bot{TELEGRAM_BOT_TOKEN}/sendPhoto"
    with open(photo_path, "rb") as photo:
        files = {"photo": photo}
        data = {"chat_id": TELEGRAM_CHAT_ID, "caption": caption}
        requests.post(url, files=files, data=data)

def publish_latest_property():
    props = requests.get(f"{API_URL}/properties/").json()
    if props:
        prop = props[-1]
        msg = f"""<b>{prop['title']}</b>
السعر: {prop['price']}
الموقع: {prop['location']}
{prop['description']}
"""
        send_message(msg)
        # لو فيه صورة، ابعتها (هتحتاج تضيف خاصية الصورة للعقار)
        # send_photo("data/property_img.jpg", caption=prop['title'])

if __name__ == "__main__":
    publish_latest_property()
    print("تم النشر على تيليجرام!")

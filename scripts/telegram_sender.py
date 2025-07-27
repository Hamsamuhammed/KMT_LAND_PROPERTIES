import sys
import requests

if len(sys.argv) < 4:
    print("Usage: python3 telegram_sender.py <BOT_TOKEN> <CHAT_ID> <MESSAGE>")
    sys.exit(1)

bot_token = sys.argv[1]
chat_id = sys.argv[2]
message = sys.argv[3]
url = f"https://api.telegram.org/bot{bot_token}/sendMessage"
payload = {"chat_id": chat_id, "text": message}
r = requests.post(url, data=payload)
print(r.json())

import requests
import sys

def send_telegram_message(token, chat_id, message):
    url = f"https://api.telegram.org/bot{token}/sendMessage"
    data = {"chat_id": chat_id, "text": message}
    response = requests.post(url, data=data)
    print(response.json())

if __name__ == "__main__":
    if len(sys.argv) < 4:
        print("Usage: python3 telegram_publisher.py <bot_token> <chat_id> <message>")
        sys.exit(1)
    token = sys.argv[1]
    chat_id = sys.argv[2]
    msg = sys.argv[3]
    send_telegram_message(token, chat_id, msg)

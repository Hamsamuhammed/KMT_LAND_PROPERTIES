import requests, os

token = os.getenv("WHATSAPP_API_TOKEN")
phone_id = os.getenv("WHATSAPP_PHONE_ID")

def send_whatsapp(phone, message):
    url = f"https://graph.facebook.com/v19.0/{phone_id}/messages"
    headers = {"Authorization": f"Bearer {token}"}
    data = {"messaging_product": "whatsapp", "to": phone, "type": "text", "text": {"body": message}}
    requests.post(url, headers=headers, json=data)

"""
push_notification.py
خدمة إرسال إشعارات Push للعملاء أو الإدارة (تتكامل مع FCM, OneSignal...)
(© KMT Land)
"""
import requests
import os

FCM_API_KEY = os.environ.get("FCM_API_KEY") or "YOUR_FCM_API_KEY"

def send_push_notification(title, body, token):
    url = "https://fcm.googleapis.com/fcm/send"
    headers = {
        "Authorization": f"key={FCM_API_KEY}",
        "Content-Type": "application/json"
    }
    data = {
        "to": token,
        "notification": {
            "title": title,
            "body": body
        }
    }
    resp = requests.post(url, headers=headers, json=data)
    return resp.status_code == 200

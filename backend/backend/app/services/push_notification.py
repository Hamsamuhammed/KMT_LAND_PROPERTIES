import requests

def send_push_notification(title, message, user_token):
    """إرسال إشعار Push لمستخدم معين"""
    # تكامل مع Firebase Cloud Messaging أو أي نظام آخر
    data = {
        "to": user_token,
        "notification": {
            "title": title,
            "body": message
        }
    }
    # placeholder endpoint:
    # requests.post("https://fcm.googleapis.com/fcm/send", json=data, headers={...})
    print(f"تم إرسال إشعار: {title} -> {user_token}")
    return True

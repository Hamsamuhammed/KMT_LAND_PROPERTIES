def publish_on_facebook(data):
    # يمكن استخدام Facebook Graph API
    return {"msg": f"تم نشر العرض على فيسبوك: {data.get('message', '')}"}

def publish_on_telegram(data):
    # يمكن استخدام python-telegram-bot أو aiogram
    return {"msg": f"تم نشر العرض على تيليجرام: {data.get('message', '')}"}

def publish_on_whatsapp(data):
    # يمكن استخدام Twilio أو pywhatkit
    return {"msg": f"تم إرسال العرض عبر واتساب: {data.get('message', '')}"}

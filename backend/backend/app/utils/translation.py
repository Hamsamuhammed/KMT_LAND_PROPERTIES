# translation.py — ترجمة ذكية آلية لأي لغة (Google Translate API أو Local)
try:
    from googletrans import Translator
    translator = Translator()
except:
    translator = None

def translate(text, dest="en"):
    if translator:
        return translator.translate(text, dest=dest).text
    return text  # fallback بدون ترجمة

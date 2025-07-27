from googletrans import Translator

def auto_translate(text, dest="en"):
    translator = Translator()
    translated = translator.translate(text, dest=dest)
    return translated.text

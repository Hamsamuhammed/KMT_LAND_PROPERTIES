def auto_summarize(text):
    """توليد ملخص ذكي لأي نص"""
    sentences = text.split(".")
    return ". ".join(sentences[:2]) + ("..." if len(sentences) > 2 else "")

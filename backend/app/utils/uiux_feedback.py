"""
uiux_feedback.py
معالجة وتخزين فيدباك العملاء مع تحليل ذكي وإشعارات.
(حقوق KMT Land)
"""
import json
import os
from datetime import datetime
from textblob import TextBlob  # استخدم أي مكتبة Sentiment

FEEDBACK_PATH = "backend/app/static/feedback_db.json"

def save_feedback(user_id, feedback, rating):
    feedbacks = []
    if os.path.exists(FEEDBACK_PATH):
        with open(FEEDBACK_PATH, "r") as f:
            feedbacks = json.load(f)
    feedback_obj = {
        "id": len(feedbacks)+1,
        "user_id": user_id,
        "feedback": feedback,
        "rating": rating,
        "date": datetime.now().isoformat()
    }
    feedbacks.append(feedback_obj)
    with open(FEEDBACK_PATH, "w") as f:
        json.dump(feedbacks, f, ensure_ascii=False, indent=2)
    return feedback_obj["id"]

def analyze_feedback(feedback):
    sentiment = TextBlob(feedback).sentiment.polarity
    if sentiment > 0.3:
        return "إيجابي"
    elif sentiment < -0.3:
        return "سلبي"
    return "محايد"

def notify_admin(user_id, feedback, rating, sentiment):
    # هنا ممكن ترسل SMS/Email أو Telegram Bot
    print(f"🔔 Feedback جديد من مستخدم {user_id}: {feedback} ({rating}/5) - التصنيف: {sentiment}")

# backend/app/utils/ai_chat.py
import openai

def ai_chat_response(prompt: str) -> str:
    openai.api_key = "YOUR_OPENAI_KEY"  # ضعي مفتاحك هنا
    response = openai.ChatCompletion.create(
        model="gpt-4o",
        messages=[
            {"role": "system", "content": "You are a smart real estate assistant."},
            {"role": "user", "content": prompt}
        ]
    )
    return response.choices[0].message.content

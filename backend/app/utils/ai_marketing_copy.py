from openai import OpenAI

def generate_ad_text(title, features, price, location):
    # تكامل OpenAI/Any LLM API
    prompt = f"اكتب نص تسويقي جذاب لعقار: {title} في {location} بسعر {price} جنيه. المميزات: {features}"
    response = OpenAI(api_key="YOUR_OPENAI_API_KEY").chat.completions.create(
        model="gpt-4o",
        messages=[{"role": "system", "content": "كاتب تسويق عقاري ذكي"},
                  {"role": "user", "content": prompt}]
    )
    return response.choices[0].message.content

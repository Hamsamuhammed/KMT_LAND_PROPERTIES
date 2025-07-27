from openai import OpenAI

def competitor_analysis(properties, area):
    prompt = f"""حلل لي بيانات المنافسين العقاريين في منطقة {area} بناءً على هذه العروض: {properties}، 
    وقارن الأسعار والمميزات، واقترح نقاط قوة وفرص استثمار."""
    response = OpenAI(api_key="YOUR_OPENAI_API_KEY").chat.completions.create(
        model="gpt-4o",
        messages=[{"role": "system", "content": "خبير تحليلات عقارية"},
                  {"role": "user", "content": prompt}]
    )
    return response.choices[0].message.content

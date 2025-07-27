from openai import OpenAI

def summarize_report(text):
    prompt = f"تلخيص احترافي لتقرير السوق أو عرض العقار التالي: {text}"
    response = OpenAI(api_key="YOUR_OPENAI_API_KEY").chat.completions.create(
        model="gpt-4o",
        messages=[{"role": "system", "content": "محلل بيانات عقارية"},
                  {"role": "user", "content": prompt}]
    )
    return response.choices[0].message.content

# scripts/openai_chat.py

import sys
import openai

if len(sys.argv) < 3:
    print("Usage: python3 scripts/openai_chat.py <API_KEY> <PROMPT>")
    sys.exit(1)

api_key = sys.argv[1]
prompt = sys.argv[2]

client = openai.OpenAI(api_key=api_key)

# بناء رسالة النظام (تعليمات للذكاء الاصطناعي)
sys_prompt = """
أنت خبير تسويق عقاري محترف.
ردك يجب أن يكون دائماً باللغة العربية المصرية.
كل رد يتكوّن من ثلاثة أقسام رئيسية بشكل واضح:
1️⃣ بوست عقاري احترافي مكتوب كأنك بتكلم العميل مباشرة وبأسلوب جذاب وعملي.
2️⃣ إعلان مختصر يصلح كإعلان أو ريلز أو ستوري (تشد الانتباه في 10-20 ثانية).
3️⃣ هاشتاجات مناسبة وقوية للنشر على فيسبوك/إنستجرام (بين 7 إلى 15 هاشتاج متنوع: عربي وإنجليزي).
افصل كل جزء بعنوان واضح وزود إيموجي مناسب.
استخدم لغة مؤثرة مختصرة، ووضح السعر والموقع لو متاح.
"""

response = client.chat.completions.create(
    model="gpt-3.5-turbo",
    messages=[
        {"role": "system", "content": sys_prompt},
        {"role": "user", "content": prompt}
    ],
    max_tokens=500
)

print(response.choices[0].message.content)

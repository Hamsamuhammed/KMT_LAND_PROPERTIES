import 'dotenv/config'; // تحميل متغيرات .env

import OpenAI from 'openai';

const openai = new OpenAI({
  apiKey: process.env.OPENAI_API_KEY, // خدي المفتاح من ملف .env
  organization: process.env.OPENAI_ORG // اختياري
});

async function main() {
  const prompt = process.argv[2] || "اكتب بوست عقاري عن شقة 140م بالتجمع الخامس بسعر مغري";
  const hashtags = "#عقارات #تجمع_الخامس #شقق_للبيع #AREVA";
  const response = await openai.chat.completions.create({
    model: "gpt-4o", // أو gpt-3.5-turbo لو عايزة الأرخص
    messages: [
      { role: "system", content: "أنت خبير تسويق عقاري محترف، اكتب إعلان قوي باللهجة المصرية مع هاشتاجات، وراعِ الجاذبية والوضوح." },
      { role: "user", content: `${prompt}\n\nأضف هاشتاجات قوية تلقائيًا:\n${hashtags}` }
    ],
    max_tokens: 300,
    temperature: 0.8,
  });
  console.log(response.choices[0].message.content);
}

main();

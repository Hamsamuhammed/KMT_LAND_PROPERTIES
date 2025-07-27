// realestate_post.mjs
import OpenAI from "openai";

const openai = new OpenAI({
  apiKey: process.env.OPENAI_API_KEY        // أو اكتب المفتاح مباشرة
});

// helper: يبني النص والهاشتاجات
function buildPrompt({ title, area, price, location }) {
  return `
أريد منك كتابة إعلان عقاري احترافي باللغة العربية الفصحى
- العنوان: ${title}
- المساحة: ${area}م²
- الموقع: ${location}
- السعر: ${price} جنيه

صيِّغ الإعلان في فقرتين جذابتين
ثم أضف في السطر الأخير 5 هاشتاجات مناسبة بالعربية والإنجليزية مثل #عقارات #RealEstate (لا تضع مسافات بين كلمة والهاشتاج).
`;
}

async function main() {
  // بيانات مثال — غيّريها وقت الحاجة
  const data = {
    title: "شقة لقطة بالتجمع الخامس",
    area: 140,
    price: "2,350,000",
    location: "كمبوند لافينير، التجمع الخامس"
  };

  const response = await openai.chat.completions.create({
    model: "gpt-3.5-turbo",          // أرخص، ويمكنك gpt-4o لو رصيدك يسمح
    messages: [{ role: "user", content: buildPrompt(data) }],
    max_tokens: 250,
    temperature: 0.7
  });

  console.log("\n---- الإعلان ----\n");
  console.log(response.choices[0].message.content);
}

main();

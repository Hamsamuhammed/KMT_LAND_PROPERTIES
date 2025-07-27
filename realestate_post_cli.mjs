// realestate_post_cli.mjs
import OpenAI from "openai";
const openai = new OpenAI({ apiKey: process.env.OPENAI_API_KEY });

const [ , , title, area, price, ...locationParts ] = process.argv;
const location = locationParts.join(" ");

async function main() {
  const prompt = `
اكتب إعلان عقاري بالعربية:
- العنوان: ${title}
- المساحة: ${area}م²
- الموقع: ${location}
- السعر: ${price} جنيه
فقرتان + 5 هاشتاجات.
`;

  const res = await openai.chat.completions.create({
    model: "gpt-3.5-turbo",
    messages: [{ role: "user", content: prompt }]
  });
  console.log(res.choices[0].message.content);
}
main();

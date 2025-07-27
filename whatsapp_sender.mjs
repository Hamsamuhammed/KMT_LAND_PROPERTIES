import 'dotenv/config'; // تحميل متغيرات .env
import fetch from 'node-fetch';

// مثال لإرسال رسالة عبر WhatsApp Cloud API
const token = process.env.WHATSAPP_API_TOKEN;
const phoneNumberId = process.env.WHATSAPP_PHONE_ID;
const to = process.argv[2];
const message = process.argv[3];

async function sendWhatsapp() {
  if (!token || !phoneNumberId) {
    console.error("⚠️ ضيفي WHATSAPP_API_TOKEN و WHATSAPP_PHONE_ID في ملف .env");
    return;
  }
  const url = `https://graph.facebook.com/v17.0/${phoneNumberId}/messages`;
  const payload = {
    messaging_product: "whatsapp",
    to: to,
    type: "text",
    text: { body: message }
  };
  const response = await fetch(url, {
    method: "POST",
    headers: {
      "Authorization": `Bearer ${token}`,
      "Content-Type": "application/json"
    },
    body: JSON.stringify(payload)
  });
  const data = await response.json();
  console.log(data);
}
sendWhatsapp();

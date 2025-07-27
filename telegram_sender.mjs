import 'dotenv/config';
import fetch from 'node-fetch';

const botToken = process.env.TELEGRAM_BOT_TOKEN;
const chatId = process.env.TELEGRAM_CHAT_ID;
const msg = process.argv[2];

async function sendTelegram() {
  if (!botToken || !chatId) {
    console.error("⚠️ ضيفي TELEGRAM_BOT_TOKEN و TELEGRAM_CHAT_ID في .env");
    return;
  }
  const url = `https://api.telegram.org/bot${botToken}/sendMessage`;
  const payload = {
    chat_id: chatId,
    text: msg,
    parse_mode: "Markdown"
  };
  const res = await fetch(url, { method: "POST", body: JSON.stringify(payload), headers: { "Content-Type": "application/json" } });
  const data = await res.json();
  console.log(data);
}
sendTelegram();

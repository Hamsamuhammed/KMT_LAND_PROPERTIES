import 'dotenv/config';
import fetch from 'node-fetch';

const PAGE_ACCESS_TOKEN = process.env.FACEBOOK_PAGE_TOKEN;
const PAGE_ID = process.env.FACEBOOK_PAGE_ID;
const msg = process.argv[2];

async function sendFacebook() {
  if (!PAGE_ACCESS_TOKEN || !PAGE_ID) {
    console.error("⚠️ ضيفي FACEBOOK_PAGE_TOKEN و FACEBOOK_PAGE_ID في .env");
    return;
  }
  const url = `https://graph.facebook.com/${PAGE_ID}/feed?message=${encodeURIComponent(msg)}&access_token=${PAGE_ACCESS_TOKEN}`;
  const res = await fetch(url, { method: "POST" });
  const data = await res.json();
  console.log(data);
}
sendFacebook();

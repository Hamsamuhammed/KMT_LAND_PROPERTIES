#!/usr/bin/env bash
set -euo pipefail

ROOT="$HOME/Aqario"
WEB="$ROOT/services/web"
APP="$WEB/src/app"
API="$APP/api"
MKT="$API/marketing"

echo "==> Create folders"
mkdir -p \
  "$MKT/whatsapp/send" \
  "$MKT/telegram/send" \
  "$MKT/instagram/publish" \
  "$MKT/facebook/webhook" \
  "$MKT/snapchat/upload-audience" \
  "$MKT/report/weekly" \
  "$API/leads/submit" \
  "$APP/dashboard/marketing" \
  "$APP/site"

# ========= util =========
mkdir -p "$MKT"
cat > "$MKT/util.ts" <<'TS'
import crypto from "crypto";
import { NextResponse } from "next/server";

export const ok = (data:any={}) => NextResponse.json({ok:true, ...data});
export const fail = (msg:string, code=400) =>
  NextResponse.json({ok:false, error:msg}, {status:code});

export function assertEnv(keys:string[]){
  const miss = keys.filter(k=>!process.env[k]);
  if(miss.length) throw new Error(`Missing env: ${miss.join(", ")}`);
}

export async function postJSON(url:string, payload:any, headers:Record<string,string>={}){
  const res = await fetch(url, {
    method:"POST",
    headers:{ "Content-Type":"application/json", ...headers },
    body: JSON.stringify(payload)
  });
  const txt = await res.text();
  if(!res.ok) throw new Error(`POST ${url} -> ${res.status} ${txt.slice(0,200)}`);
  try { return JSON.parse(txt); } catch { return {}; }
}

export function verifyFacebookSignature(raw:string, sig?:string|null){
  const secret = process.env.FB_APP_SECRET || "";
  if(!secret || !sig || !sig.startsWith("sha1=")) return false;
  const sent = sig.slice(5);
  const exp  = crypto.createHmac("sha1", secret).update(raw).digest("hex");
  return crypto.timingSafeEqual(Buffer.from(sent), Buffer.from(exp));
}
TS

# ========= WhatsApp (impl) =========
cat > "$MKT/whatsapp/send/route.ts" <<'TS'
import { ok, fail, assertEnv, postJSON } from "../../util";
export async function POST(req:Request){
  try{
    assertEnv(["WHATSAPP_ACCESS_TOKEN","WHATSAPP_PHONE_NUMBER_ID"]);
    const { to, text } = await req.json();
    if(!to || !text) return fail("Required: to, text");
    const url = `https://graph.facebook.com/v19.0/${process.env.WHATSAPP_PHONE_NUMBER_ID}/messages`;
    const payload = { messaging_product:"whatsapp", to, type:"text", text:{ body:text } };
    const res = await postJSON(url, payload, { Authorization:`Bearer ${process.env.WHATSAPP_ACCESS_TOKEN!}` });
    return ok({sent:true, res});
  }catch(e:any){ return fail(e.message, 500); }
}
TS

# ========= Telegram (impl) =========
cat > "$MKT/telegram/send/route.ts" <<'TS'
import { ok, fail, assertEnv } from "../../util";
export async function POST(req:Request){
  try{
    assertEnv(["TELEGRAM_BOT_TOKEN"]);
    const { chatId, text } = await req.json();
    const cid = chatId || process.env.TELEGRAM_CHAT_ID;
    if(!cid || !text) return fail("Required: text (+ chatId or TELEGRAM_CHAT_ID)");
    const url = `https://api.telegram.org/bot${process.env.TELEGRAM_BOT_TOKEN}/sendMessage`;
    const form = new URLSearchParams({ chat_id:String(cid), text, parse_mode:"HTML" });
    const r = await fetch(url, { method:"POST", body: form });
    const j = await r.json();
    if(!j.ok) throw new Error(JSON.stringify(j));
    return ok({sent:true});
  }catch(e:any){ return fail(e.message, 500); }
}
TS

# ========= Instagram (impl) =========
cat > "$MKT/instagram/publish/route.ts" <<'TS'
import { ok, fail, assertEnv, postJSON } from "../../util";
export async function POST(req:Request){
  try{
    assertEnv(["IG_USER_ID","IG_ACCESS_TOKEN"]);
    const { imageUrl, caption = "" } = await req.json();
    if(!imageUrl) return fail("Required: imageUrl");
    const base = `https://graph.facebook.com/v19.0/${process.env.IG_USER_ID}`;
    const token = process.env.IG_ACCESS_TOKEN!;
    const { id: creation_id } = await postJSON(`${base}/media?access_token=${token}`, { image_url:imageUrl, caption });
    if(!creation_id) throw new Error("Create media container failed");
    const res = await postJSON(`${base}/media_publish?access_token=${token}`, { creation_id });
    return ok({published:true, res});
  }catch(e:any){ return fail(e.message, 500); }
}
TS

# ========= Facebook webhook =========
cat > "$MKT/facebook/webhook/route.ts" <<'TS'
import { ok, fail, verifyFacebookSignature } from "../../util";

export async function GET(req:Request){
  const url = new URL(req.url);
  const mode = url.searchParams.get("hub.mode");
  const token = url.searchParams.get("hub.verify_token");
  const challenge = url.searchParams.get("hub.challenge") || "";
  if(mode==="subscribe" && token===process.env.FB_WEBHOOK_VERIFY_TOKEN){
    return new Response(challenge, { status:200 });
  }
  return new Response("Verify token mismatch", { status:403 });
}

export async function POST(req:Request){
  try{
    const raw = await req.text();
    const sig = req.headers.get("x-hub-signature");
    if(!verifyFacebookSignature(raw, sig)) return fail("Invalid signature", 403);
    console.log("[FB Webhook] payload:", raw);
    return ok({received:true});
  }catch(e:any){ return fail(e.message, 500); }
}
TS

# ========= Snapchat CSV (return file) =========
cat > "$MKT/snapchat/upload-audience/route.ts" <<'TS'
import { fail, assertEnv } from "../../util";
export async function POST(req:Request){
  try{
    assertEnv(["SC_API_TOKEN","SC_ORG_ID","SC_AD_ACCOUNT_ID"]); // للتأكد فقط
    const { leads } = await req.json();
    if(!Array.isArray(leads)) return fail("Required: leads[]");
    const csv = ["email,phone,name", ...leads.map((l:any)=>`${l.email??""},${l.phone??""},${(l.name??"").replace(/,/g," ")}`)].join("\n");
    return new Response(csv, { status:200, headers:{
      "Content-Type":"text/csv; charset=utf-8",
      "Content-Disposition":'attachment; filename="snapchat_audience.csv"'
    }});
  }catch(e:any){ return fail(e.message, 500); }
}
TS

# ========= Leads submit =========
cat > "$API/leads/submit/route.ts" <<'TS'
import { ok, fail } from "../../marketing/util";
export async function POST(req:Request){
  try{
    const lead = await req.json();
    if(!lead?.phone && !lead?.email) return fail("Required: phone or email");
    console.log("[Lead] new:", lead);
    return ok({received:true});
  }catch(e:any){ return fail(e.message, 500); }
}
TS

# ========= Weekly report =========
cat > "$MKT/report/weekly/route.ts" <<'TS'
import { ok } from "../../util";
export async function POST(){ return ok({ report:"sent (placeholder)" }); }
TS

# ========= Landing & Dashboard =========
cat > "$APP/site/page.tsx" <<'TSX'
"use client";
import { useState } from "react";
export default function SitePage(){
  const [form,setForm]=useState({name:"",phone:"",email:""});
  const [msg,setMsg]=useState<string|undefined>();
  async function submit(e:React.FormEvent){e.preventDefault();
    const r = await fetch("/api/leads/submit",{method:"POST",body:JSON.stringify(form)});
    const j = await r.json(); setMsg(j.ok?"تم الاستلام 👌":j.error||"فشل");
  }
  return (<main className="min-h-screen p-6 flex items-center justify-center bg-gray-50">
    <form onSubmit={submit} className="bg-white rounded-2xl shadow p-6 space-y-3 w-full max-w-md">
      <h1 className="text-2xl font-bold">احجز استشارة عقارية</h1>
      <input className="w-full border rounded p-2" placeholder="الاسم"  onChange={e=>setForm({...form,name:e.target.value})}/>
      <input className="w-full border rounded p-2" placeholder="الموبايل" onChange={e=>setForm({...form,phone:e.target.value})}/>
      <input className="w-full border rounded p-2" placeholder="الإيميل" onChange={e=>setForm({...form,email:e.target.value})}/>
      <button className="w-full bg-black text-white rounded-lg py-2">إرسال</button>
      {msg && <p className="text-center">{msg}</p>}
    </form></main>);
}
TSX

cat > "$APP/dashboard/marketing/page.tsx" <<'TSX'
"use client";
async function post(path:string, body:any={}){
  const r = await fetch(path, { method:"POST", body: JSON.stringify(body) });
  return r.json().catch(()=>({ok:false}));
}
export default function MarketingDash(){
  return (<main className="p-6 space-y-3">
    <h1 className="text-2xl font-bold">Marketing Hub</h1>
    <div className="grid grid-cols-2 md:grid-cols-3 gap-3">
      <button onClick={()=>post("/api/marketing/send-whatsapp",{to:prompt("رقم؟")||"",text:prompt("النص؟")||""})}
        className="bg-emerald-600 text-white rounded-lg py-2 px-3">Send WhatsApp</button>
      <button onClick={()=>post("/api/marketing/send-telegram",{text:prompt("النص؟")||""})}
        className="bg-sky-600 text-white rounded-lg py-2 px-3">Send Telegram</button>
      <button onClick={()=>post("/api/marketing/instagram-publish",{imageUrl:prompt("Image URL؟")||"",caption:prompt("Caption؟")||""})}
        className="bg-pink-600 text-white rounded-lg py-2 px-3">Publish IG</button>
      <button onClick={async()=>{
        const leads=[{name:"T1",email:"a@a.com",phone:"201001112223"}];
        const r=await fetch("/api/marketing/snapchat/upload-audience",{method:"POST",body:JSON.stringify({leads})});
        const b=await r.blob(); const a=document.createElement("a");
        a.href=URL.createObjectURL(b); a.download="snapchat_audience.csv"; a.click();
      }} className="bg-yellow-400 rounded-lg py-2 px-3">Snapchat CSV</button>
      <a className="bg-black text-white rounded-lg py-2 px-3 text-center" href="/site">Landing</a>
    </div>
  </main>);
}
TSX

# ========= .env.local (placeholder) =========
cat > "$WEB/.env.local" <<'ENV'
WHATSAPP_PHONE_NUMBER_ID=
WHATSAPP_ACCESS_TOKEN=
TELEGRAM_BOT_TOKEN=
TELEGRAM_CHAT_ID=
IG_USER_ID=
IG_ACCESS_TOKEN=
FB_APP_SECRET=
FB_WEBHOOK_VERIFY_TOKEN=
SC_API_TOKEN=
SC_ORG_ID=
SC_AD_ACCOUNT_ID=
NEXT_PUBLIC_SITE_NAME=Aqario
ENV

# ========= Shims لأسماء المسارات اللي كتبتيها =========
# /api/marketing/send-whatsapp -> يعيد استخدام whatsapp/send
mkdir -p "$MKT/send-whatsapp" "$MKT/send-telegram" "$MKT/instagram-publish"
cat > "$MKT/send-whatsapp/route.ts" <<'TS'
export { POST } from "../whatsapp/send/route";
TS
cat > "$MKT/send-telegram/route.ts" <<'TS'
export { POST } from "../telegram/send/route";
TS
cat > "$MKT/instagram-publish/route.ts" <<'TS'
export { POST } from "../instagram/publish/route";
TS

echo "==> Done. Routes & pages created."

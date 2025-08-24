#!/usr/bin/env bash
set -euo pipefail

ROOT="$HOME/Aqario"
WEB="$ROOT/services/web"
APP="$WEB/src/app"
API="$APP/api"
MKT="$API/marketing"
MARKETING_DATA="$ROOT/services/marketing"
EXPORTS="$MARKETING_DATA/exports"

echo "==> Create folders"
mkdir -p \
  "$MKT/util" \
  "$MKT/whatsapp/send" \
  "$MKT/whatsapp/template" \
  "$MKT/whatsapp/media" \
  "$MKT/telegram/send" \
  "$MKT/telegram/send-photo" \
  "$MKT/instagram/publish" \
  "$MKT/instagram/publish-video" \
  "$MKT/facebook/webhook" \
  "$MKT/snapchat/upload-audience" \
  "$MKT/report/weekly" \
  "$MKT/generate-facebook" \
  "$MKT/generate-snapchat" \
  "$MKT/sample" \
  "$API/leads/submit" \
  "$APP/dashboard/marketing" \
  "$APP/site" \
  "$MARKETING_DATA" "$EXPORTS"

# ========== util ==========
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

export async function postForm(url:string, form:Record<string,string|Blob>) {
  const fd = new FormData();
  Object.entries(form).forEach(([k,v])=> fd.append(k, v as any));
  const r = await fetch(url, { method:"POST", body: fd });
  const txt = await r.text();
  if(!r.ok) throw new Error(`POST ${url} -> ${r.status} ${txt.slice(0,200)}`);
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

# ========== WhatsApp: Text ==========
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

# ========== WhatsApp: Template ==========
cat > "$MKT/whatsapp/template/route.ts" <<'TS'
import { ok, fail, assertEnv, postJSON } from "../../util";
export async function POST(req:Request){
  try{
    assertEnv(["WHATSAPP_ACCESS_TOKEN","WHATSAPP_PHONE_NUMBER_ID"]);
    const { to, template, lang="en_US", components=[] } = await req.json();
    if(!to || !template) return fail("Required: to, template");
    const url = `https://graph.facebook.com/v19.0/${process.env.WHATSAPP_PHONE_NUMBER_ID}/messages`;
    const payload = {
      messaging_product:"whatsapp",
      to,
      type:"template",
      template:{ name:template, language:{code:lang}, components }
    };
    const res = await postJSON(url, payload, { Authorization:`Bearer ${process.env.WHATSAPP_ACCESS_TOKEN!}` });
    return ok({sent:true, res});
  }catch(e:any){ return fail(e.message, 500); }
}
TS

# ========== WhatsApp: Media ==========
cat > "$MKT/whatsapp/media/route.ts" <<'TS'
import { ok, fail, assertEnv, postJSON } from "../../util";
export async function POST(req:Request){
  try{
    assertEnv(["WHATSAPP_ACCESS_TOKEN","WHATSAPP_PHONE_NUMBER_ID"]);
    const { to, mediaUrl, caption="", kind="image" } = await req.json();
    if(!to || !mediaUrl) return fail("Required: to, mediaUrl");
    const url = `https://graph.facebook.com/v19.0/${process.env.WHATSAPP_PHONE_NUMBER_ID}/messages`;
    const payload:any = { messaging_product:"whatsapp", to, type:kind };
    payload[kind] = { link: mediaUrl, caption };
    const res = await postJSON(url, payload, { Authorization:`Bearer ${process.env.WHATSAPP_ACCESS_TOKEN!}` });
    return ok({sent:true, res});
  }catch(e:any){ return fail(e.message, 500); }
}
TS

# ========== Telegram: Text ==========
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

# ========== Telegram: Photo ==========
cat > "$MKT/telegram/send-photo/route.ts" <<'TS'
import { ok, fail, assertEnv } from "../../util";
export async function POST(req:Request){
  try{
    assertEnv(["TELEGRAM_BOT_TOKEN"]);
    const { chatId, photoUrl, caption="" } = await req.json();
    const cid = chatId || process.env.TELEGRAM_CHAT_ID;
    if(!cid || !photoUrl) return fail("Required: photoUrl (+ chatId or TELEGRAM_CHAT_ID)");
    const url = `https://api.telegram.org/bot${process.env.TELEGRAM_BOT_TOKEN}/sendPhoto`;
    const form = new URLSearchParams({ chat_id:String(cid), photo:photoUrl, caption, parse_mode:"HTML" });
    const r = await fetch(url, { method:"POST", body: form });
    const j = await r.json();
    if(!j.ok) throw new Error(JSON.stringify(j));
    return ok({sent:true});
  }catch(e:any){ return fail(e.message, 500); }
}
TS

# ========== Instagram: Image ==========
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

# ========== Instagram: Video ==========
cat > "$MKT/instagram/publish-video/route.ts" <<'TS'
import { ok, fail, assertEnv, postJSON } from "../../util";
export async function POST(req:Request){
  try{
    assertEnv(["IG_USER_ID","IG_ACCESS_TOKEN"]);
    const { videoUrl, caption = "" } = await req.json();
    if(!videoUrl) return fail("Required: videoUrl");
    const base = `https://graph.facebook.com/v19.0/${process.env.IG_USER_ID}`;
    const token = process.env.IG_ACCESS_TOKEN!;
    const { id: creation_id } = await postJSON(`${base}/media?access_token=${token}`, { media_type:"VIDEO", video_url:videoUrl, caption });
    if(!creation_id) throw new Error("Create media container failed");
    const res = await postJSON(`${base}/media_publish?access_token=${token}`, { creation_id });
    return ok({published:true, res});
  }catch(e:any){ return fail(e.message, 500); }
}
TS

# ========== Facebook webhook ==========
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

# ========== Snapchat CSV (download response) ==========
cat > "$MKT/snapchat/upload-audience/route.ts" <<'TS'
import { fail } from "../../util";
export async function POST(req:Request){
  try{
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

# ========== Leads submit ==========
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

# ========== Weekly report placeholder ==========
cat > "$MKT/report/weekly/route.ts" <<'TS'
import { ok } from "../../util";
export async function POST(){ return ok({ report:"sent (placeholder)" }); }
TS

# ========== CSV Generators ==========
cat > "$MKT/sample/route.ts" <<'TS'
import { ok, fail } from "../util";
import { writeFile } from "fs/promises";
export async function POST(){
  try{
    const path = process.env.MARKETING_LEADS_PATH || `${process.cwd()}/../../../../services/marketing/leads.csv`;
    const rows = [
      "full_name,email,phone,country,city,tag",
      "Sara Ali,sara@example.com,201001112233,EG,Cairo,buyer",
      "Mohamed Zaki,mzaki@example.com,966500112233,SA,Riyadh,investor"
    ].join("\n");
    await writeFile(path, rows, "utf8");
    return ok({ path });
  }catch(e:any){ return fail(e.message,500); }
}
TS

cat > "$MKT/generate-facebook/route.ts" <<'TS'
import { ok, fail } from "../util";
import { readFile, writeFile, mkdir } from "fs/promises";
import { dirname } from "path";

export async function POST(){
  try{
    const base = `${process.cwd()}/../../../../services/marketing`;
    const src  = `${base}/leads.csv`;
    const outDir = `${base}/exports`;
    const out = `${outDir}/facebook_audience.csv`;
    await mkdir(outDir, { recursive:true });
    const csv = await readFile(src, "utf8");
    // Facebook-friendly: keep header or normalize if needed
    const lines = csv.trim().split(/\r?\n/);
    const header = lines.shift()!;
    const normalized = [header, ...lines].join("\n");
    await writeFile(out, normalized, "utf8");
    return ok({ saved: out });
  }catch(e:any){ return fail(`Generate FB CSV: ${e.message}`, 500); }
}
TS

cat > "$MKT/generate-snapchat/route.ts" <<'TS'
import { ok, fail } from "../util";
import { readFile, writeFile, mkdir } from "fs/promises";
export async function POST(){
  try{
    const base = `${process.cwd()}/../../../../services/marketing`;
    const src  = `${base}/leads.csv`;
    const outDir = `${base}/exports`;
    const out = `${outDir}/snapchat_audience.csv`;
    await mkdir(outDir, { recursive:true });
    const csv = await readFile(src, "utf8");
    // Transform -> email,phone,name only
    const rows = csv.trim().split(/\r?\n/).map(l=>l.split(","));
    const head = rows.shift()!;
    const H = (k:string)=> head.indexOf(k);
    const iName=H("full_name"), iEmail=H("email"), iPhone=H("phone");
    const outRows = ["email,phone,name", ...rows.map(r=>`${r[iEmail]||""},${r[iPhone]||""},${(r[iName]||"").replace(/,/g," ")}`)];
    await writeFile(out, outRows.join("\n"), "utf8");
    return ok({ saved: out });
  }catch(e:any){ return fail(`Generate SC CSV: ${e.message}`, 500); }
}
TS

# ========== Landing & Dashboard ==========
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
async function jpost(path:string, body:any={}){ const r=await fetch(path,{method:"POST",body:JSON.stringify(body)}); return r.json(); }
export default function MarketingDash(){
  const ask=(q:string)=>prompt(q)||"";
  return (<main className="p-6 space-y-4">
    <h1 className="text-3xl font-bold">Marketing Hub</h1>

    <section className="space-y-2">
      <h2 className="text-xl font-semibold">Messaging</h2>
      <div className="grid grid-cols-2 md:grid-cols-3 gap-3">
        <button onClick={()=>jpost("/api/marketing/send-whatsapp",{to:ask("رقم؟"),text:ask("النص؟")})} className="bg-emerald-600 text-white rounded-lg py-2 px-3">WhatsApp Text</button>
        <button onClick={()=>jpost("/api/marketing/whatsapp/template",{to:ask("رقم؟"),template:ask("اسم التيمبلت؟ (مثال: hello_world)")})} className="bg-emerald-700 text-white rounded-lg py-2 px-3">WhatsApp Template</button>
        <button onClick={()=>jpost("/api/marketing/whatsapp/media",{to:ask("رقم؟"),mediaUrl:ask("رابط صورة/فيديو؟"),caption:ask("Caption؟"),kind:ask("image|video|document")||"image"})} className="bg-emerald-800 text-white rounded-lg py-2 px-3">WhatsApp Media</button>

        <button onClick={()=>jpost("/api/marketing/send-telegram",{text:ask("Telegram نص؟")})} className="bg-sky-600 text-white rounded-lg py-2 px-3">Telegram Text</button>
        <button onClick={()=>jpost("/api/marketing/send-telegram-photo",{photoUrl:ask("Telegram صورة URL؟"),caption:ask("Caption؟")})} className="bg-sky-700 text-white rounded-lg py-2 px-3">Telegram Photo</button>

        <button onClick={()=>jpost("/api/marketing/instagram-publish",{imageUrl:ask("IG صورة URL؟"),caption:ask("Caption؟")})} className="bg-pink-600 text-white rounded-lg py-2 px-3">Instagram Image</button>
        <button onClick={()=>jpost("/api/marketing/instagram-publish-video",{videoUrl:ask("IG فيديو URL؟"),caption:ask("Caption؟")})} className="bg-pink-700 text-white rounded-lg py-2 px-3">Instagram Video</button>
      </div>
    </section>

    <section className="space-y-2">
      <h2 className="text-xl font-semibold">Audiences & CSV</h2>
      <div className="grid grid-cols-2 md:grid-cols-3 gap-3">
        <button onClick={()=>jpost("/api/marketing/sample")} className="bg-gray-800 text-white rounded-lg py-2 px-3">توليد Leads عينة</button>
        <button onClick={()=>jpost("/api/marketing/generate-facebook")} className="bg-black text-white rounded-lg py-2 px-3">توليد Facebook CSV</button>
        <button onClick={()=>jpost("/api/marketing/generate-snapchat")} className="bg-yellow-500 rounded-lg py-2 px-3">توليد Snapchat CSV</button>
        <a className="bg-indigo-600 text-white rounded-lg py-2 px-3 text-center" href="/site">فتح Landing</a>
      </div>
      <p className="text-sm opacity-80">ستجدي الملفات تحت: <code>services/marketing/exports/</code></p>
    </section>
  </main>);
}
TSX

# ========== .env.local ==========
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

# ========== Shims (الأسماء المختصرة) ==========
mkdir -p "$MKT/send-whatsapp" "$MKT/send-telegram" "$MKT/instagram-publish"
mkdir -p "$MKT/send-whatsapp-template" "$MKT/send-whatsapp-media" "$MKT/send-telegram-photo" "$MKT/instagram-publish-video"

cat > "$MKT/send-whatsapp/route.ts" <<'TS'
export { POST } from "../whatsapp/send/route";
TS
cat > "$MKT/send-whatsapp-template/route.ts" <<'TS'
export { POST } from "../whatsapp/template/route";
TS
cat > "$MKT/send-whatsapp-media/route.ts" <<'TS'
export { POST } from "../whatsapp/media/route";
TS
cat > "$MKT/send-telegram/route.ts" <<'TS'
export { POST } from "../telegram/send/route";
TS
cat > "$MKT/send-telegram-photo/route.ts" <<'TS'
export { POST } from "../telegram/send-photo/route";
TS
cat > "$MKT/instagram-publish/route.ts" <<'TS'
export { POST } from "../instagram/publish/route";
TS
cat > "$MKT/instagram-publish-video/route.ts" <<'TS'
export { POST } from "../instagram/publish-video/route";
TS

echo "==> v2 pack done."

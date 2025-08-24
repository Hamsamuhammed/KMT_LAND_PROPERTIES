#!/usr/bin/env bash
set -euo pipefail

ROOT="$HOME/Aqario"
WEB="$ROOT/services/web"
APP="$WEB/src/app"
API="$APP/api"
MKT="$API/marketing"
DATA="$ROOT/services/marketing"
EXP="$DATA/exports"

say(){ echo -e "\n\033[1;36m==> $*\033[0m"; }
mv_if(){ # mv if exists
  [ -e "$1" ] && { mkdir -p "$(dirname "$2")"; mv -f "$1" "$2"; echo "moved: $1 -> $2"; } || true
}
ensure(){ mkdir -p "$1"; }

say "Ensure required folders"
ensure "$MKT" "$MKT/whatsapp/send" "$MKT/whatsapp/template" "$MKT/whatsapp/media"
ensure "$MKT/telegram/send" "$MKT/telegram/send-photo"
ensure "$MKT/instagram/publish" "$MKT/instagram/publish-video"
ensure "$MKT/facebook/webhook" "$MKT/snapchat/upload-audience"
ensure "$MKT/report/weekly" "$MKT/generate-facebook" "$MKT/generate-snapchat" "$MKT/sample"
ensure "$API/leads/submit" "$APP/dashboard/marketing" "$APP/site" "$DATA" "$EXP"

say "Move any files you created بأسماء مختصرة لمساراتها الصحيحة"
# مسارات مختصرة كان ممكن تتكتب بالخطأ:
mv_if "$MKT/send-whatsapp/route.ts"          "$MKT/whatsapp/send/route.ts"
mv_if "$MKT/send-whatsapp-template/route.ts" "$MKT/whatsapp/template/route.ts"
mv_if "$MKT/send-whatsapp-media/route.ts"    "$MKT/whatsapp/media/route.ts"
mv_if "$MKT/send-telegram/route.ts"          "$MKT/telegram/send/route.ts"
mv_if "$MKT/send-telegram-photo/route.ts"    "$MKT/telegram/send-photo/route.ts"
mv_if "$MKT/instagram-publish/route.ts"      "$MKT/instagram/publish/route.ts"
mv_if "$MKT/instagram-publish-video/route.ts" "$MKT/instagram/publish-video/route.ts"

# محاولات مسار خاطئ شفتها في الصور:
mv_if "$APP/api/marketing/send-whatsapp/route.ts"  "$MKT/whatsapp/send/route.ts"
mv_if "$APP/api/marketing/send-telegram/route.ts"  "$MKT/telegram/send/route.ts"
mv_if "$APP/api/marketing/instagram-publish/route.ts" "$MKT/instagram/publish/route.ts"

say "Create any missing core files with safe defaults (لن يoverwrite لو موجود)"
put(){ # write file only if missing
  local f="$1"; shift
  if [ ! -f "$f" ]; then
    mkdir -p "$(dirname "$f")"
    cat > "$f" <<< "$*"
    echo "created: $f"
  fi
}

# util
put "$MKT/util.ts" 'import crypto from "crypto"; import { NextResponse } from "next/server";
export const ok=(d:any={})=>NextResponse.json({ok:true,...d});
export const fail=(m:string,c=400)=>NextResponse.json({ok:false,error:m},{status:c});
export function assertEnv(ks:string[]){const miss=ks.filter(k=>!process.env[k]); if(miss.length) throw new Error(`Missing env: ${miss.join(", ")}`);}
export async function postJSON(u:string,p:any,h:Record<string,string>={}){const r=await fetch(u,{method:"POST",headers:{"Content-Type":"application/json",...h},body:JSON.stringify(p)});const t=await r.text();if(!r.ok)throw new Error(`POST ${u} -> ${r.status} ${t.slice(0,160)}`);try{return JSON.parse(t);}catch{return{};}}
export function verifyFacebookSignature(raw:string,s?:string|null){const sec=process.env.FB_APP_SECRET||""; if(!sec||!s||!s.startsWith("sha1="))return false; const sent=s.slice(5);const exp=crypto.createHmac("sha1",sec).update(raw).digest("hex");return crypto.timingSafeEqual(Buffer.from(sent),Buffer.from(exp));}
'

# WhatsApp
put "$MKT/whatsapp/send/route.ts" 'import { ok, fail, assertEnv, postJSON } from "../../util";
export async function POST(req:Request){try{assertEnv(["WHATSAPP_ACCESS_TOKEN","WHATSAPP_PHONE_NUMBER_ID"]);
const {to,text}=await req.json(); if(!to||!text) return fail("Required: to, text");
const url=`https://graph.facebook.com/v19.0/${process.env.WHATSAPP_PHONE_NUMBER_ID}/messages`;
const payload={messaging_product:"whatsapp",to,type:"text",text:{body:text}};
const res=await postJSON(url,payload,{Authorization:`Bearer ${process.env.WHATSAPP_ACCESS_TOKEN!}`}); return ok({sent:true,res});
}catch(e:any){return fail(e.message,500);}}'
put "$MKT/whatsapp/template/route.ts" 'import { ok, fail, assertEnv, postJSON } from "../../util";
export async function POST(req:Request){try{assertEnv(["WHATSAPP_ACCESS_TOKEN","WHATSAPP_PHONE_NUMBER_ID"]);
const {to,template,lang="en_US",components=[]}=await req.json(); if(!to||!template) return fail("Required: to, template");
const url=`https://graph.facebook.com/v19.0/${process.env.WHATSAPP_PHONE_NUMBER_ID}/messages`;
const payload={messaging_product:"whatsapp",to,type:"template",template:{name:template,language:{code:lang},components}};
const res=await postJSON(url,payload,{Authorization:`Bearer ${process.env.WHATSAPP_ACCESS_TOKEN!}`}); return ok({sent:true,res});
}catch(e:any){return fail(e.message,500);}}'
put "$MKT/whatsapp/media/route.ts" 'import { ok, fail, assertEnv, postJSON } from "../../util";
export async function POST(req:Request){try{assertEnv(["WHATSAPP_ACCESS_TOKEN","WHATSAPP_PHONE_NUMBER_ID"]);
const {to,mediaUrl,caption="",kind="image"}=await req.json(); if(!to||!mediaUrl) return fail("Required: to, mediaUrl");
const url=`https://graph.facebook.com/v19.0/${process.env.WHATSAPP_PHONE_NUMBER_ID}/messages`;
const payload:any={messaging_product:"whatsapp",to,type:kind}; payload[kind]={link:mediaUrl,caption};
const res=await postJSON(url,payload,{Authorization:`Bearer ${process.env.WHATSAPP_ACCESS_TOKEN!}`}); return ok({sent:true,res});
}catch(e:any){return fail(e.message,500);}}'

# Telegram
put "$MKT/telegram/send/route.ts" 'import { ok, fail, assertEnv } from "../../util";
export async function POST(req:Request){try{assertEnv(["TELEGRAM_BOT_TOKEN"]);
const {chatId,text}=await req.json(); const cid=chatId||process.env.TELEGRAM_CHAT_ID; if(!cid||!text) return fail("Required: text (+ chatId or TELEGRAM_CHAT_ID)");
const url=`https://api.telegram.org/bot${process.env.TELEGRAM_BOT_TOKEN}/sendMessage`;
const form=new URLSearchParams({chat_id:String(cid),text,parse_mode:"HTML"}); const r=await fetch(url,{method:"POST",body:form}); const j=await r.json();
if(!j.ok) throw new Error(JSON.stringify(j)); return ok({sent:true});}catch(e:any){return fail(e.message,500);}}'
put "$MKT/telegram/send-photo/route.ts" 'import { ok, fail, assertEnv } from "../../util";
export async function POST(req:Request){try{assertEnv(["TELEGRAM_BOT_TOKEN"]);
const {chatId,photoUrl,caption=""}=await req.json(); const cid=chatId||process.env.TELEGRAM_CHAT_ID; if(!cid||!photoUrl) return fail("Required: photoUrl (+ chatId or TELEGRAM_CHAT_ID)");
const url=`https://api.telegram.org/bot${process.env.TELEGRAM_BOT_TOKEN}/sendPhoto`;
const form=new URLSearchParams({chat_id:String(cid),photo:photoUrl,caption,parse_mode:"HTML"}); const r=await fetch(url,{method:"POST",body:form}); const j=await r.json();
if(!j.ok) throw new Error(JSON.stringify(j)); return ok({sent:true});}catch(e:any){return fail(e.message,500);}}'

# Instagram
put "$MKT/instagram/publish/route.ts" 'import { ok, fail, assertEnv, postJSON } from "../../util";
export async function POST(req:Request){try{assertEnv(["IG_USER_ID","IG_ACCESS_TOKEN"]);
const {imageUrl,caption=""}=await req.json(); if(!imageUrl) return fail("Required: imageUrl");
const base=`https://graph.facebook.com/v19.0/${process.env.IG_USER_ID}`; const token=process.env.IG_ACCESS_TOKEN!;
const {id:creation_id}=await postJSON(`${base}/media?access_token=${token}`,{image_url:imageUrl,caption});
if(!creation_id) throw new Error("Create media container failed");
const res=await postJSON(`${base}/media_publish?access_token=${token}`,{creation_id}); return ok({published:true,res});
}catch(e:any){return fail(e.message,500);}}'
put "$MKT/instagram/publish-video/route.ts" 'import { ok, fail, assertEnv, postJSON } from "../../util";
export async function POST(req:Request){try{assertEnv(["IG_USER_ID","IG_ACCESS_TOKEN"]);
const {videoUrl,caption=""}=await req.json(); if(!videoUrl) return fail("Required: videoUrl");
const base=`https://graph.facebook.com/v19.0/${process.env.IG_USER_ID}`; const token=process.env.IG_ACCESS_TOKEN!;
const {id:creation_id}=await postJSON(`${base}/media?access_token=${token}`,{media_type:"VIDEO",video_url:videoUrl,caption});
if(!creation_id) throw new Error("Create media container failed");
const res=await postJSON(`${base}/media_publish?access_token=${token}`,{creation_id}); return ok({published:true,res});
}catch(e:any){return fail(e.message,500);}}'

# Facebook webhook
put "$MKT/facebook/webhook/route.ts" 'import { ok, fail, verifyFacebookSignature } from "../../util";
export async function GET(req:Request){const u=new URL(req.url); const m=u.searchParams.get("hub.mode"); const t=u.searchParams.get("hub.verify_token"); const c=u.searchParams.get("hub.challenge")||""; if(m==="subscribe"&&t===process.env.FB_WEBHOOK_VERIFY_TOKEN){return new Response(c,{status:200});} return new Response("Verify token mismatch",{status:403});}
export async function POST(req:Request){try{const raw=await req.text(); const sig=req.headers.get("x-hub-signature"); if(!verifyFacebookSignature(raw,sig)) return fail("Invalid signature",403); console.log("[FB Webhook]",raw); return ok({received:true});}catch(e:any){return fail(e.message,500);}}'

# Snapchat upload & CSV generators + sample
put "$MKT/snapchat/upload-audience/route.ts" 'import { fail } from "../../util";
export async function POST(req:Request){try{const {leads}=await req.json(); if(!Array.isArray(leads)) return fail("Required: leads[]");
const csv=["email,phone,name",...leads.map((l:any)=>`${l.email??""},${l.phone??""},${(l.name??"").replace(/,/g," ")}`)].join("\n");
return new Response(csv,{status:200,headers:{"Content-Type":"text/csv; charset=utf-8","Content-Disposition":'attachment; filename="snapchat_audience.csv"'}});}catch(e:any){return fail(e.message,500);}}'
put "$MKT/generate-facebook/route.ts" 'import { ok, fail } from "../util"; import { readFile, writeFile, mkdir } from "fs/promises";
export async function POST(){try{const base=`${process.cwd()}/../../../../services/marketing`; const src=`${base}/leads.csv`; const dir=`${base}/exports`; const out=`${dir}/facebook_audience.csv`;
await mkdir(dir,{recursive:true}); const csv=await readFile(src,"utf8"); await writeFile(out,csv.trim()+"\n","utf8"); return ok({saved:out});}catch(e:any){return fail(`Generate FB CSV: ${e.message}`,500);}}'
put "$MKT/generate-snapchat/route.ts" 'import { ok, fail } from "../util"; import { readFile, writeFile, mkdir } from "fs/promises";
export async function POST(){try{const base=`${process.cwd()}/../../../../services/marketing`; const src=`${base}/leads.csv`; const dir=`${base}/exports`; const out=`${dir}/snapchat_audience.csv`;
await mkdir(dir,{recursive:true}); const rows=(await readFile(src,"utf8")).trim().split(/\r?\n/).map(l=>l.split(",")); const head=rows.shift()!; const H=(k:string)=>head.indexOf(k);
const iN=H("full_name"), iE=H("email"), iP=H("phone"); const outRows=["email,phone,name", ...rows.map(r=>`${r[iE]||""},${r[iP]||""},${(r[iN]||"").replace(/,/g," ")}`)];
await writeFile(out,outRows.join("\n")+"\n","utf8"); return ok({saved:out});}catch(e:any){return fail(`Generate SC CSV: ${e.message}`,500);}}'
put "$MKT/sample/route.ts" 'import { ok, fail } from "../util"; import { writeFile } from "fs/promises";
export async function POST(){try{const path=process.env.MARKETING_LEADS_PATH||`${process.cwd()}/../../../../services/marketing/leads.csv`;
const rows=["full_name,email,phone,country,city,tag","Sara Ali,sara@example.com,201001112233,EG,Cairo,buyer","Mohamed Zaki,mzaki@example.com,966500112233,SA,Riyadh,investor"].join("\n");
await writeFile(path,rows,"utf8"); return ok({path});}catch(e:any){return fail(e.message,500);}}'

# Leads submit + UI pages
put "$API/leads/submit/route.ts" 'import { ok, fail } from "../../marketing/util";
export async function POST(req:Request){try{const lead=await req.json(); if(!lead?.phone && !lead?.email) return fail("Required: phone or email"); console.log("[Lead] new:",lead); return ok({received:true});}catch(e:any){return fail(e.message,500);}}'
put "$APP/site/page.tsx" '"use client"; import { useState } from "react";
export default function SitePage(){ const [form,setForm]=useState({name:\"\",phone:\"\",email:\"\"}); const [msg,setMsg]=useState<string|undefined>();
async function submit(e:React.FormEvent){e.preventDefault(); const r=await fetch(\"/api/leads/submit\",{method:\"POST\",body:JSON.stringify(form)}); const j=await r.json(); setMsg(j.ok?\"تم الاستلام 👌\":j.error||\"فشل\");}
return (<main className=\"min-h-screen p-6 flex items-center justify-center bg-gray-50\"><form onSubmit={submit} className=\"bg-white rounded-2xl shadow p-6 space-y-3 w-full max-w-md\">
<h1 className=\"text-2xl font-bold\">احجز استشارة عقارية</h1>
<input className=\"w-full border rounded p-2\" placeholder=\"الاسم\" onChange={e=>setForm({...form,name:e.target.value})}/>
<input className=\"w-full border rounded p-2\" placeholder=\"الموبايل\" onChange={e=>setForm({...form,phone:e.target.value})}/>
<input className=\"w-full border rounded p-2\" placeholder=\"الإيميل\" onChange={e=>setForm({...form,email:e.target.value})}/>
<button className=\"w-full bg-black text-white rounded-lg py-2\">إرسال</button>{msg&&<p className=\"text-center\">{msg}</p>}
</form></main>); }'
put "$APP/dashboard/marketing/page.tsx" '"use client"; async function jpost(p:string,b:any={}){const r=await fetch(p,{method:\"POST\",body:JSON.stringify(b)}); return r.json();}
export default function MarketingDash(){ const ask=(q:string)=>prompt(q)||\"\"; return (<main className=\"p-6 space-y-4\">
<h1 className=\"text-3xl font-bold\">Marketing Hub</h1>
<section className=\"space-y-2\"><h2 className=\"text-xl font-semibold\">Messaging</h2>
<div className=\"grid grid-cols-2 md:grid-cols-3 gap-3\">
<button onClick={()=>jpost(\"/api/marketing/whatsapp/send\",{to:ask(\"رقم؟\"),text:ask(\"النص؟\")})} className=\"bg-emerald-600 text-white rounded-lg py-2 px-3\">WhatsApp Text</button>
<button onClick={()=>jpost(\"/api/marketing/whatsapp/template\",{to:ask(\"رقم؟\"),template:ask(\"Template؟\")})} className=\"bg-emerald-700 text-white rounded-lg py-2 px-3\">WhatsApp Template</button>
<button onClick={()=>jpost(\"/api/marketing/whatsapp/media\",{to:ask(\"رقم؟\"),mediaUrl:ask(\"رابط صورة/فيديو؟\"),caption:ask(\"Caption؟\"),kind:ask(\"image|video|document\")||\"image\"})} className=\"bg-emerald-800 text-white rounded-lg py-2 px-3\">WhatsApp Media</button>
<button onClick={()=>jpost(\"/api/marketing/telegram/send\",{text:ask(\"Telegram نص؟\")})} className=\"bg-sky-600 text-white rounded-lg py-2 px-3\">Telegram Text</button>
<button onClick={()=>jpost(\"/api/marketing/telegram/send-photo\",{photoUrl:ask(\"Telegram صورة URL؟\"),caption:ask(\"Caption؟\")})} className=\"bg-sky-700 text-white rounded-lg py-2 px-3\">Telegram Photo</button>
<button onClick={()=>jpost(\"/api/marketing/instagram/publish\",{imageUrl:ask(\"IG صورة URL؟\"),caption:ask(\"Caption؟\")})} className=\"bg-pink-600 text-white rounded-lg py-2 px-3\">Instagram Image</button>
<button onClick={()=>jpost(\"/api/marketing/instagram/publish-video\",{videoUrl:ask(\"IG فيديو URL؟\"),caption:ask(\"Caption؟\")})} className=\"bg-pink-700 text-white rounded-lg py-2 px-3\">Instagram Video</button>
</div></section>
<section className=\"space-y-2\"><h2 className=\"text-xl font-semibold\">Audiences & CSV</h2>
<div className=\"grid grid-cols-2 md:grid-cols-3 gap-3\">
<button onClick={()=>jpost(\"/api/marketing/sample\")} className=\"bg-gray-800 text-white rounded-lg py-2 px-3\">توليد Leads عينة</button>
<button onClick={()=>jpost(\"/api/marketing/generate-facebook\")} className=\"bg-black text-white rounded-lg py-2 px-3\">توليد Facebook CSV</button>
<button onClick={()=>jpost(\"/api/marketing/generate-snapchat\")} className=\"bg-yellow-500 rounded-lg py-2 px-3\">توليد Snapchat CSV</button>
<a className=\"bg-indigo-600 text-white rounded-lg py-2 px-3 text-center\" href=\"/site\">فتح Landing</a>
</div><p className=\"text-sm opacity-80\">الملفات: <code>services/marketing/exports/</code></p></section></main>); }'

# .env.local
put "$WEB/.env.local" 'WHATSAPP_PHONE_NUMBER_ID=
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
'

say "Ensure sample CSV exists"
[ -f "$DATA/leads.csv" ] || cat > "$DATA/leads.csv" <<CSV
full_name,email,phone,country,city,tag
Sara Ali,sara@example.com,201001112233,EG,Cairo,buyer
Mohamed Zaki,mzaki@example.com,966500112233,SA,Riyadh,investor
CSV

say "Install deps if needed (web)"
cd "$WEB"
if [ -f package.json ]; then
  if command -v pnpm >/dev/null 2>&1 && [ -f pnpm-lock.yaml ]; then pnpm i --silent; elif command -v yarn >/dev/null 2>&1 && [ -f yarn.lock ]; then yarn --silent; else npm i --silent; fi
fi

say "Restart PM2 apps if exist"
pm2 restart aqario-web || true
pm2 restart aqario-api || true
pm2 save || true

say "Quick checks"
echo " - Dashboard:  http://localhost:3000/dashboard/marketing"
echo " - Landing:    http://localhost:3000/site"
echo " - API sample: POST /api/marketing/sample"

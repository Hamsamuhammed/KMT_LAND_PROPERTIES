#!/usr/bin/env bash
set -euo pipefail

R="$HOME/Aqario/services/web/src/app/api/marketing"

say(){ echo -e "\n\033[1;36m==> $*\033[0m"; }
put(){ f="$1"; shift; mkdir -p "$(dirname "$f")"; cat > "$f" <<'TS'
'"$@"'
TS
echo "wrote: $f"; }

say "Write util.ts (helpers + responses)"
put "$R/util.ts" $'import crypto from "crypto";
import { NextResponse } from "next/server";
export const ok=(d:any={})=>NextResponse.json({ok:true,...d});
export const fail=(m:string,s=400)=>NextResponse.json({ok:false,error:m},{status:s});
export function assertEnv(keys:string[]){const miss=keys.filter(k=>!process.env[k]); if(miss.length) throw new Error("Missing env: "+miss.join(","));}
export async function postJSON(url:string,body:any,headers:Record<string,string>={}){
  const r=await fetch(url,{method:"POST",headers:{"Content-Type":"application/json",...headers},body:JSON.stringify(body)});
  const t=await r.text(); if(!r.ok) throw new Error(`${r.status} ${t.slice(0,180)}`); try{return JSON.parse(t);}catch{return{}}
}
export function sha256(x:string){return crypto.createHash("sha256").update(x).digest("hex")}
export function normEmail(e?:string){return (e||"").trim().toLowerCase()}
export function normPhone(p?:string){const d=(p||"").replace(/\D/g,""); return d.startsWith("00")?d.slice(2):d}
'

say "WhatsApp routes"
put "$R/whatsapp/send/route.ts" $'import { ok, fail, assertEnv, postJSON } from "../../util";
export async function POST(req:Request){try{
  assertEnv(["WHATSAPP_ACCESS_TOKEN","WHATSAPP_PHONE_NUMBER_ID"]);
  const {to,text}=await req.json(); if(!to||!text) return fail("Required: to, text");
  const url=`https://graph.facebook.com/v19.0/${process.env.WHATSAPP_PHONE_NUMBER_ID}/messages`;
  const payload={messaging_product:"whatsapp",to,type:"text",text:{body:text}};
  const res=await postJSON(url,payload,{Authorization:`Bearer ${process.env.WHATSAPP_ACCESS_TOKEN!}`});
  return ok({sent:true,res});
}catch(e:any){return fail(e.message,500);}}'
put "$R/whatsapp/template/route.ts" $'import { ok, fail, assertEnv, postJSON } from "../../util";
export async function POST(req:Request){try{
  assertEnv(["WHATSAPP_ACCESS_TOKEN","WHATSAPP_PHONE_NUMBER_ID"]);
  const {to,template,lang="en_US",components=[]}=await req.json(); if(!to||!template) return fail("Required: to, template");
  const url=`https://graph.facebook.com/v19.0/${process.env.WHATSAPP_PHONE_NUMBER_ID}/messages`;
  const payload={messaging_product:"whatsapp",to,type:"template",template:{name:template,language:{code:lang},components}};
  const res=await postJSON(url,payload,{Authorization:`Bearer ${process.env.WHATSAPP_ACCESS_TOKEN!}`});
  return ok({sent:true,res});
}catch(e:any){return fail(e.message,500);}}'
put "$R/whatsapp/media/route.ts" $'import { ok, fail, assertEnv, postJSON } from "../../util";
export async function POST(req:Request){try{
  assertEnv(["WHATSAPP_ACCESS_TOKEN","WHATSAPP_PHONE_NUMBER_ID"]);
  const {to,mediaUrl,caption="",kind="image"}=await req.json(); if(!to||!mediaUrl) return fail("Required: to, mediaUrl");
  const url=`https://graph.facebook.com/v19.0/${process.env.WHATSAPP_PHONE_NUMBER_ID}/messages`;
  const payload:any={messaging_product:"whatsapp",to,type:kind}; payload[kind]={link:mediaUrl,caption};
  const res=await postJSON(url,payload,{Authorization:`Bearer ${process.env.WHATSAPP_ACCESS_TOKEN!}`});
  return ok({sent:true,res});
}catch(e:any){return fail(e.message,500);}}'

say "Telegram routes"
put "$R/telegram/send/route.ts" $'import { ok, fail, assertEnv } from "../../util";
export async function POST(req:Request){try{
  assertEnv(["TELEGRAM_BOT_TOKEN"]);
  const {chatId,text}=await req.json();
  const cid = chatId || process.env.TELEGRAM_CHAT_ID; if(!cid||!text) return fail("Required: text (+ chatId or TELEGRAM_CHAT_ID)");
  const form=new URLSearchParams({chat_id:String(cid),text,parse_mode:"HTML"});
  const r=await fetch(`https://api.telegram.org/bot${process.env.TELEGRAM_BOT_TOKEN}/sendMessage`,{method:"POST",body:form});
  const j=await r.json(); if(!j.ok) throw new Error(JSON.stringify(j)); return ok({sent:true});
}catch(e:any){return fail(e.message,500);}}'
put "$R/telegram/send-photo/route.ts" $'import { ok, fail, assertEnv } from "../../util";
export async function POST(req:Request){try{
  assertEnv(["TELEGRAM_BOT_TOKEN"]);
  const {chatId,photoUrl,caption=""}=await req.json();
  const cid = chatId || process.env.TELEGRAM_CHAT_ID; if(!cid||!photoUrl) return fail("Required: photoUrl (+ chatId or TELEGRAM_CHAT_ID)");
  const form=new URLSearchParams({chat_id:String(cid),photo:photoUrl,caption,parse_mode:"HTML"});
  const r=await fetch(`https://api.telegram.org/bot${process.env.TELEGRAM_BOT_TOKEN}/sendPhoto`,{method:"POST",body:form});
  const j=await r.json(); if(!j.ok) throw new Error(JSON.stringify(j)); return ok({sent:true});
}catch(e:any){return fail(e.message,500);}}'

say "Instagram routes"
put "$R/instagram/publish/route.ts" $'import { ok, fail, assertEnv, postJSON } from "../../util";
export async function POST(req:Request){try{
  assertEnv(["IG_USER_ID","IG_ACCESS_TOKEN"]);
  const {imageUrl,caption=""}=await req.json(); if(!imageUrl) return fail("Required: imageUrl");
  const base=`https://graph.facebook.com/v19.0/${process.env.IG_USER_ID}`; const token=process.env.IG_ACCESS_TOKEN!;
  const {id:creation_id}=await postJSON(`${base}/media?access_token=${token}`,{image_url:imageUrl,caption});
  if(!creation_id) throw new Error("Create media failed");
  const res=await postJSON(`${base}/media_publish?access_token=${token}`,{creation_id});
  return ok({published:true,res});
}catch(e:any){return fail(e.message,500);}}'
put "$R/instagram/publish-video/route.ts" $'import { ok, fail, assertEnv, postJSON } from "../../util";
export async function POST(req:Request){try{
  assertEnv(["IG_USER_ID","IG_ACCESS_TOKEN"]);
  const {videoUrl,caption=""}=await req.json(); if(!videoUrl) return fail("Required: videoUrl");
  const base=`https://graph.facebook.com/v19.0/${process.env.IG_USER_ID}`; const token=process.env.IG_ACCESS_TOKEN!;
  const {id:creation_id}=await postJSON(`${base}/media?access_token=${token}`,{media_type:"VIDEO",video_url:videoUrl,caption});
  if(!creation_id) throw new Error("Create media failed");
  const res=await postJSON(`${base}/media_publish?access_token=${token}`,{creation_id});
  return ok({published:true,res});
}catch(e:any){return fail(e.message,500);}}'

say "Facebook webhook"
put "$R/facebook/webhook/route.ts" $'import { NextResponse } from "next/server";
import { verifyFacebookSignature, ok, fail } from "../../util";
export async function GET(req:Request){const u=new URL(req.url);const m=u.searchParams.get("hub.mode");const t=u.searchParams.get("hub.verify_token");const c=u.searchParams.get("hub.challenge")||""; if(m==="subscribe"&&t===process.env.FB_WEBHOOK_VERIFY_TOKEN) return new Response(c,{status:200}); return new Response("Verify token mismatch",{status:403});}
export async function POST(req:Request){try{const raw=await req.text(); const sig=req.headers.get("x-hub-signature"); if(!verifyFacebookSignature(raw,sig)) return fail("Invalid signature",403); console.log("[FB Webhook]",raw); return ok({received:true});}catch(e:any){return fail(e.message,500);}}'

say "Snapchat routes"
put "$R/snapchat/create-audience/route.ts" $'import { NextResponse } from "next/server";
const ok=(d:any={})=>NextResponse.json({ok:true,...d}); const fail=(m:string,s=400)=>NextResponse.json({ok:false,error:m},{status:s});
const BASE="https://adsapi.snapchat.com/v1";
async function token(){
  const body=new URLSearchParams({grant_type:"refresh_token",refresh_token:process.env.SNAPCHAT_REFRESH_TOKEN||"",client_id:process.env.SNAPCHAT_CLIENT_ID||"",client_secret:process.env.SNAPCHAT_CLIENT_SECRET||""});
  const r=await fetch("https://accounts.snapchat.com/login/oauth2/access_token",{method:"POST",headers:{"Content-Type":"application/x-www-form-urlencoded"},body});
  const j=await r.json(); if(!r.ok) throw new Error(JSON.stringify(j)); return j.access_token as string;
}
export async function POST(req:Request){try{
  const {name}=await req.json(); if(!name) return fail("name required");
  const t=await token(); const payload={segment:{name,ad_account_id:process.env.SNAPCHAT_AD_ACCOUNT_ID!,organization_id:process.env.SNAPCHAT_ORG_ID!,description:"Aqario audience",type:"FIRST_PARTY",subtype:"CONTACTS"}};
  const r=await fetch(`${BASE}/segments`,{method:"POST",headers:{Authorization:`Bearer ${t}`,"Content-Type":"application/json"},body:JSON.stringify(payload)});
  const j=await r.json(); if(!r.ok) throw new Error(JSON.stringify(j)); return ok({segment:j.segment});
}catch(e:any){return fail(e.message,500);}}'
put "$R/snapchat/upload-audience/route.ts" $'import { NextResponse } from "next/server"; import { sha256, normEmail, normPhone } from "../../util";
const ok=(d:any={})=>NextResponse.json({ok:true,...d}); const fail=(m:string,s=400)=>NextResponse.json({ok:false,error:m},{status:s});
const BASE="https://adsapi.snapchat.com/v1";
async function token(){
  const body=new URLSearchParams({grant_type:"refresh_token",refresh_token:process.env.SNAPCHAT_REFRESH_TOKEN||"",client_id:process.env.SNAPCHAT_CLIENT_ID||"",client_secret:process.env.SNAPCHAT_CLIENT_SECRET||""});
  const r=await fetch("https://accounts.snapchat.com/login/oauth2/access_token",{method:"POST",headers:{"Content-Type":"application/x-www-form-urlencoded"},body});
  const j=await r.json(); if(!r.ok) throw new Error(JSON.stringify(j)); return j.access_token as string;
}
export async function POST(req:Request){try{
  const {segment_id,leads}=await req.json(); if(!segment_id||!Array.isArray(leads)) return fail("segment_id & leads[] required");
  const t=await token();
  const members=leads.map((l:any)=>{const e=normEmail(l.email),p=normPhone(l.phone); return {hashed_email:e?sha256(e):undefined,hashed_phone:p?sha256(p):undefined};});
  const payload={segment_membership:{segment_id,members,operation:"ADD"}};
  const r=await fetch(`${BASE}/segment_memberships`,{method:"POST",headers:{Authorization:`Bearer ${t}`,"Content-Type":"application/json"},body:JSON.stringify(payload)});
  const j=await r.json(); if(!r.ok) throw new Error(JSON.stringify(j)); return ok({result:j.segment_membership});
}catch(e:any){return fail(e.message,500);}}'

say "Drive upload route"
put "$R/upload-drive/route.ts" $'import { NextResponse } from "next/server"; import { google } from "googleapis"; import { readFile } from "fs/promises";
const ok=(d:any={})=>NextResponse.json({ok:true,...d}); const fail=(m:string,s=400)=>NextResponse.json({ok:false,error:m},{status:s});
export async function POST(req:Request){try{
  const keyPath=process.env.GOOGLE_DRIVE_SA_KEY_PATH!, folderId=process.env.GOOGLE_DRIVE_FOLDER_ID!;
  if(!keyPath||!folderId) return fail("Missing GOOGLE_DRIVE_* env");
  const {name="upload.txt",content=""}=await req.json();
  const key=JSON.parse(await readFile(keyPath,"utf8"));
  const auth=new google.auth.JWT(key.client_email,undefined,key.private_key,["https://www.googleapis.com/auth/drive.file"]);
  const drive=google.drive({version:"v3",auth});
  const r=await drive.files.create({requestBody:{name,parents:[folderId],mimeType:"text/plain"},media:{mimeType:"text/plain",body:content},fields:"id,name,webViewLink,webContentLink"});
  return ok({file:r.data});
}catch(e:any){return fail(e.message,500);}}'
say "Done."

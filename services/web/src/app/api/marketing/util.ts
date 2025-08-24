import crypto from "crypto";
import { NextResponse } from "next/server";

export const ok = (d:any={}) => NextResponse.json({ok:true, ...d});
export const fail = (m:string, s=400) => NextResponse.json({ok:false, error:m}, {status:s});

export function assertEnv(keys:string[]){
  const miss = keys.filter(k => !process.env[k]);
  if (miss.length) throw new Error("Missing env: " + miss.join(","));
}

export async function postJSON(url:string, body:any, headers:Record<string,string>={}){
  const r = await fetch(url, {
    method: "POST",
    headers: {"Content-Type":"application/json", ...headers},
    body: JSON.stringify(body)
  });
  const t = await r.text();
  if (!r.ok) throw new Error(`${r.status} ${t.slice(0,180)}`);
  try { return JSON.parse(t); } catch { return {}; }
}

export function sha256(x:string){ return crypto.createHash("sha256").update(x).digest("hex"); }
export function normEmail(e?:string){ return (e||"").trim().toLowerCase(); }
export function normPhone(p?:string){ const d=(p||"").replace(/\D/g,""); return d.startsWith("00")?d.slice(2):d; }

/** Verify X-Hub-Signature (Facebook/WhatsApp) */
export function verifyFacebookSignature(raw:string, sig?:string|null){
  const secret = process.env.FB_APP_SECRET || "";
  if (!secret || !sig || !sig.startsWith("sha1=")) return false;
  const sent = sig.slice(5);
  const exp  = crypto.createHmac("sha1", secret).update(raw).digest("hex");
  return crypto.timingSafeEqual(Buffer.from(sent), Buffer.from(exp));
}

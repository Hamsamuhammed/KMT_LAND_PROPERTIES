#!/usr/bin/env bash
set -euo pipefail

ROOT="$HOME/Aqario"
WEB="$ROOT/services/web"
APIS="$WEB/src/app/api"
DASH="$WEB/src/app/dashboard"
SITE="$WEB/src/app/site"
UTIL="$APIS/marketing"

echo "==> Create folders"
mkdir -p "$UTIL/facebook/webhook" \
         "$UTIL/instagram/publish" \
         "$UTIL/snapchat/upload-audience" \
         "$UTIL/telegram/send" \
         "$UTIL/whatsapp/send" \
         "$UTIL/report/weekly" \
         "$APIS/leads/submit" \
         "$DASH/marketing" \
         "$SITE" \
         "$ROOT/scripts" \
         "$ROOT/services/marketing/exports"

# -------- .env.local (قيمي المتغيرات لاحقاً) --------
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

# -------- util.ts --------
cat > "$UTIL/util.ts" <<'TS'
import crypto from "crypto";
import { NextResponse } from "next/server";

export const ok = (data: any = {}) => NextResponse.json({ ok: true, ...data });
export const fail = (msg: string, code = 400) =>
  NextResponse.json({ ok: false, error: msg }, { status: code });

export function assertEnv(keys: string[]) {
  const missing = keys.filter((k) => !process.env[k]);
  if (missing.length) throw new Error(`Missing env: ${missing.join(", ")}`);
}

export async function postJSON(url: string, payload: any, headers: Record<string, string> = {}) {
  const res = await fetch(url, {
    method: "POST",
    headers: { "Content-Type": "application/json", ...headers },
    body: JSON.stringify(payload),
  });
  if (!res.ok) {
    const text = await res.text().catch(() => "");
    throw new Error(`POST ${url} failed: ${res.status} ${text}`);
  }
  try { return await res.json(); } catch { return {}; }
}

export function verifyFacebookSignature(raw: string, sigHeader?: string | null) {
  const appSecret = process.env.FB_APP_SECRET || "";
  if (!appSecret) return false;
  if (!sigHeader || !sigHeader.startsWith("sha1=")) return false;
  const got = sigHeader.slice(5);
  const expect = crypto.createHmac("sha1", appSecret).update(raw).digest("hex");
  return crypto.timingSafeEqual(Buffer.from(got), Buffer.from(expect));
}
TS

# -------- WhatsApp send --------
cat > "$UTIL/whatsapp/send/route.ts" <<'TS'
import { ok, fail, assertEnv, postJSON } from "../../util";

export async function POST(req: Request) {
  try {
    assertEnv(["WHATSAPP_ACCESS_TOKEN","WHATSAPP_PHONE_NUMBER_ID"]);
    const { to, text } = await req.json();
    if (!to || !text) return fail("Required: to, text");

    const url = `https://graph.facebook.com/v19.0/${process.env.WHATSAPP_PHONE_NUMBER_ID}/messages`;
    const payload = { messaging_product: "whatsapp", to, type: "text", text: { body: text } };
    const res = await postJSON(url, payload, { Authorization: `Bearer ${process.env.WHATSAPP_ACCESS_TOKEN!}` });
    return ok({ sent: true, res });
  } catch (e:any) { return fail(e.message, 500); }
}
TS

# -------- Telegram send --------
cat > "$UTIL/telegram/send/route.ts" <<'TS'
import { ok, fail, assertEnv } from "../../util";

export async function POST(req: Request) {
  try {
    assertEnv(["TELEGRAM_BOT_TOKEN"]);
    const { chatId, text } = await req.json();
    const cid = chatId || process.env.TELEGRAM_CHAT_ID;
    if (!cid || !text) return fail("Required: text (+ chatId or TELEGRAM_CHAT_ID)");

    const url = `https://api.telegram.org/bot${process.env.TELEGRAM_BOT_TOKEN}/sendMessage`;
    const form = new URLSearchParams({ chat_id: String(cid), text, parse_mode: "HTML" });
    const res = await fetch(url, { method: "POST", body: form });
    const json = await res.json();
    if (!json.ok) throw new Error(JSON.stringify(json));
    return ok({ sent: true });
  } catch (e:any) { return fail(e.message, 500); }
}
TS

# -------- Instagram publish --------
cat > "$UTIL/instagram/publish/route.ts" <<'TS'
import { ok, fail, assertEnv, postJSON } from "../../util";

export async function POST(req: Request) {
  try {
    assertEnv(["IG_USER_ID","IG_ACCESS_TOKEN"]);
    const { imageUrl, caption = "" } = await req.json();
    if (!imageUrl) return fail("Required: imageUrl");

    const base = `https://graph.facebook.com/v19.0/${process.env.IG_USER_ID}`;
    const token = process.env.IG_ACCESS_TOKEN!;

    const createRes = await postJSON(`${base}/media?access_token=${token}`, { image_url: imageUrl, caption });
    const creation_id = createRes.id;
    if (!creation_id) throw new Error("Cannot create IG media container");

    const publishRes = await postJSON(`${base}/media_publish?access_token=${token}`, { creation_id });
    return ok({ published: true, publishRes });
  } catch (e:any) { return fail(e.message, 500); }
}
TS

# -------- Facebook webhook (GET verify + POST) --------
cat > "$UTIL/facebook/webhook/route.ts" <<'TS'
import { ok, fail, verifyFacebookSignature } from "../../util";

export async function GET(req: Request) {
  const { searchParams } = new URL(req.url);
  const mode = searchParams.get("hub.mode");
  const token = searchParams.get("hub.verify_token");
  const challenge = searchParams.get("hub.challenge");
  if (mode === "subscribe" && token === process.env.FB_WEBHOOK_VERIFY_TOKEN) {
    return new Response(challenge || "", { status: 200 });
  }
  return new Response("Verify token mismatch", { status: 403 });
}

export async function POST(req: Request) {
  try {
    const raw = await req.text();
    const sig = req.headers.get("x-hub-signature");
    if (!verifyFacebookSignature(raw, sig)) return fail("Invalid signature", 403);
    console.log("[FB Lead] payload:", raw);

    if (process.env.TELEGRAM_BOT_TOKEN && process.env.TELEGRAM_CHAT_ID) {
      const url = `https://api.telegram.org/bot${process.env.TELEGRAM_BOT_TOKEN}/sendMessage`;
      const form = new URLSearchParams({ chat_id: process.env.TELEGRAM_CHAT_ID!, text: `🔔 New FB Lead:\n${raw}` });
      await fetch(url, { method: "POST", body: form }).catch(() => {});
    }
    return ok({ received: true });
  } catch (e:any) { return fail(e.message, 500); }
}
TS

# -------- Snapchat export (CSV) --------
cat > "$UTIL/snapchat/upload-audience/route.ts" <<'TS'
import { fail, assertEnv } from "../../util";

export async function POST(req: Request) {
  try {
    assertEnv(["SC_API_TOKEN","SC_ORG_ID","SC_AD_ACCOUNT_ID"]);
    const { leads } = await req.json();
    if (!Array.isArray(leads)) return fail("Required: leads[]");

    const csv = ["email,phone,name", ...leads.map((l:any)=>`${l.email??""},${l.phone??""},${(l.name??"").replace(/,/g," ")}`)].join("\n");
    return new Response(csv, { status: 200, headers: {
      "Content-Type":"text/csv; charset=utf-8",
      "Content-Disposition":'attachment; filename="snapchat_audience.csv"'
    }});
  } catch (e:any) { return fail(e.message, 500); }
}
TS

# -------- Lead submit --------
cat > "$APIS/leads/submit/route.ts" <<'TS'
import { ok, fail } from "../../marketing/util";

export async function POST(req: Request) {
  try {
    const lead = await req.json();
    if (!lead?.phone && !lead?.email) return fail("Required: phone or email");

    console.log("[Lead] new:", lead);

    if (process.env.TELEGRAM_BOT_TOKEN && process.env.TELEGRAM_CHAT_ID) {
      const url = `https://api.telegram.org/bot${process.env.TELEGRAM_BOT_TOKEN}/sendMessage`;
      const form = new URLSearchParams({ chat_id: process.env.TELEGRAM_CHAT_ID!, text: `📥 Lead جديد:\n${JSON.stringify(lead,null,2)}` });
      await fetch(url, { method:"POST", body: form }).catch(()=>{});
    }

    if (process.env.WHATSAPP_ACCESS_TOKEN && process.env.WHATSAPP_PHONE_NUMBER_ID && lead.phone) {
      const url = `https://graph.facebook.com/v19.0/${process.env.WHATSAPP_PHONE_NUMBER_ID}/messages`;
      await fetch(url, {
        method:"POST",
        headers:{ "Content-Type":"application/json", Authorization:`Bearer ${process.env.WHATSAPP_ACCESS_TOKEN}` },
        body: JSON.stringify({ messaging_product:"whatsapp", to: lead.phone, type:"text", text:{ body:"أهلاً! فريق أكاريو هيتواصل معاك خلال دقائق 🙌"} })
      }).catch(()=>{});
    }

    return ok({ received: true });
  } catch (e:any) { return fail(e.message, 500); }
}
TS

# -------- Weekly report --------
cat > "$UTIL/report/weekly/route.ts" <<'TS'
import { ok } from "../../util";

export async function POST() {
  if (process.env.TELEGRAM_BOT_TOKEN && process.env.TELEGRAM_CHAT_ID) {
    const url = `https://api.telegram.org/bot${process.env.TELEGRAM_BOT_TOKEN}/sendMessage`;
    const form = new URLSearchParams({ chat_id: process.env.TELEGRAM_CHAT_ID!, text: `📊 Weekly Report: (placeholder)` });
    await fetch(url, { method: "POST", body: form }).catch(() => {});
  }
  return ok({ report: "sent" });
}
TS

# -------- Landing page (/site) --------
cat > "$SITE/page.tsx" <<'TSX'
"use client";
import { useState } from "react";

export default function SitePage() {
  const [form, setForm] = useState({ name: "", phone: "", email: "" });
  const [status, setStatus] = useState<string | null>(null);

  async function submit(e: React.FormEvent) {
    e.preventDefault();
    setStatus("loading");
    const res = await fetch("/api/leads/submit", { method: "POST", body: JSON.stringify(form) });
    const j = await res.json();
    setStatus(j.ok ? "ok" : j.error || "fail");
  }

  return (
    <main className="min-h-screen flex items-center justify-center bg-gray-50 p-6">
      <div className="w-full max-w-lg bg-white rounded-2xl shadow p-6 space-y-4">
        <h1 className="text-2xl font-bold">احجز استشارة عقارية</h1>
        <form onSubmit={submit} className="space-y-3">
          <input className="w-full border rounded p-2" placeholder="الاسم"
            value={form.name} onChange={(e)=>setForm({...form, name:e.target.value})}/>
          <input className="w-full border rounded p-2" placeholder="رقم الموبايل"
            value={form.phone} onChange={(e)=>setForm({...form, phone:e.target.value})}/>
          <input className="w-full border rounded p-2" placeholder="الإيميل (اختياري)"
            value={form.email} onChange={(e)=>setForm({...form, email:e.target.value})}/>
          <button className="w-full rounded-lg bg-black text-white py-2">إرسال</button>
        </form>
        {status === "loading" && <p>جارٍ الإرسال…</p>}
        {status === "ok" && <p className="text-green-600">تم استلام طلبك 👌</p>}
        {status && status !== "ok" && status !== "loading" && <p className="text-red-600">{status}</p>}
      </div>
    </main>
  );
}
TSX

# -------- Marketing dashboard (/dashboard/marketing) --------
cat > "$DASH/marketing/page.tsx" <<'TSX'
"use client";
import { useState } from "react";

async function call(path: string, body: any = {}) {
  const res = await fetch(path, { method: "POST", body: JSON.stringify(body) });
  return res.json().catch(()=>({}));
}

export default function MarketingDashboard() {
  const [log, setLog] = useState<string>("");

  async function sendWhatsApp() {
    const r = await call("/api/marketing/whatsapp/send", {
      to: prompt("رقم واتساب الدولي؟ (مثال: 20100xxxxxxx)") || "",
      text: prompt("النص؟") || "",
    });
    setLog(JSON.stringify(r, null, 2));
  }
  async function sendTelegram() {
    const r = await call("/api/marketing/telegram/send", {
      chatId: prompt("Telegram Chat ID (اختياري)") || undefined,
      text: prompt("النص؟") || "",
    });
    setLog(JSON.stringify(r, null, 2));
  }
  async function publishInstagram() {
    const r = await call("/api/marketing/instagram/publish", {
      imageUrl: prompt("رابط الصورة؟") || "",
      caption: prompt("Caption؟") || "",
    });
    setLog(JSON.stringify(r, null, 2));
  }
  async function exportSnapCSV() {
    const leads = [
      { name:"Test 1", phone:"201001112223", email:"a@a.com" },
      { name:"Test 2", phone:"", email:"b@b.com" },
    ];
    const res = await fetch("/api/marketing/snapchat/upload-audience", {
      method:"POST", body: JSON.stringify({ leads })
    });
    const blob = await res.blob();
    const a = document.createElement("a");
    a.href = URL.createObjectURL(blob);
    a.download = "snapchat_audience.csv";
    a.click();
  }

  return (
    <main className="p-6 space-y-4">
      <h1 className="text-2xl font-bold">لوحة التسويق — Aqario</h1>
      <div className="grid grid-cols-2 md:grid-cols-3 gap-3">
        <button onClick={sendWhatsApp} className="rounded-lg bg-emerald-600 text-white py-2 px-3">واتساب</button>
        <button onClick={sendTelegram} className="rounded-lg bg-sky-600 text-white py-2 px-3">تيليجرام</button>
        <button onClick={publishInstagram} className="rounded-lg bg-pink-600 text-white py-2 px-3">إنستجرام</button>
        <button onClick={exportSnapCSV} className="rounded-lg bg-yellow-500 text-black py-2 px-3">سناب شات (CSV)</button>
        <a href="/site" className="rounded-lg bg-black text-white py-2 px-3 text-center">الموقع (Landing)</a>
        <a href="/api/marketing/facebook/webhook" className="rounded-lg bg-blue-700 text-white py-2 px-3 text-center">FB Webhook (Verify)</a>
      </div>
      <pre className="bg-gray-900 text-green-200 p-3 rounded-lg overflow-auto text-sm">{log || "النتائج هتظهر هنا…"}</pre>
    </main>
  );
}
TSX

# -------- كرون تقرير أسبوعي --------
cat > "$ROOT/scripts/cron-marketing-report.sh" <<'SH'
#!/usr/bin/env bash
set -euo pipefail
BASE="http://localhost:3000"
curl -fsS -X POST "$BASE/api/marketing/report/weekly" >/dev/null || true
SH
chmod +x "$ROOT/scripts/cron-marketing-report.sh"

# -------- تثبيت وتشغيل الويب تحت PM2 --------
if [ -f "$WEB/package.json" ]; then
  echo "==> Installing web deps..."
  cd "$WEB"
  npm i --legacy-peer-deps >/dev/null 2>&1 || npm i
  echo "==> Start/Restart PM2: aqario-web"
  pm2 start "npm -- run dev -p 3000" --name aqario-web >/dev/null 2>&1 || true
  pm2 restart aqario-web >/dev/null 2>&1 || true
  pm2 save >/dev/null 2>&1 || true
fi

echo "==> DONE"
echo "Open: http://localhost:3000/dashboard/marketing  و  http://localhost:3000/site"

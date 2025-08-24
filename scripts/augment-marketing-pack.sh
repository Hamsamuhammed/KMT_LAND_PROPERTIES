#!/usr/bin/env bash
set -euo pipefail

ROOT="$HOME/Aqario"
WEB="$ROOT/services/web"
APP="$WEB/src/app"
API="$APP/api"
MKT="$API/marketing"
DATA="$ROOT/services/marketing"
EXP="$DATA/exports"
REP="$DATA/reports"

say(){ echo -e "\n\033[1;36m==> $*\033[0m"; }
put(){ f="$1"; shift; [ -f "$f" ] || { mkdir -p "$(dirname "$f")"; cat > "$f" <<< "$*"; echo "created: $f"; }; }

say "Ensure dirs"
mkdir -p "$MKT/whatsapp/document" "$MKT/telegram/send-video" "$MKT/instagram/publish-carousel" \
         "$MKT/upload-drive" "$MKT/report/weekly" "$REP" "$EXP"

# ===== Routes =====

# WhatsApp Document
put "$MKT/whatsapp/document/route.ts" 'import { ok, fail, assertEnv, postJSON } from "../../util";
export async function POST(req:Request){try{
  assertEnv(["WHATSAPP_ACCESS_TOKEN","WHATSAPP_PHONE_NUMBER_ID"]);
  const {to,docUrl,filename="file.pdf",caption=""}=await req.json();
  if(!to||!docUrl) return fail("Required: to, docUrl");
  const url=`https://graph.facebook.com/v19.0/${process.env.WHATSAPP_PHONE_NUMBER_ID}/messages`;
  const payload={messaging_product:"whatsapp",to,type:"document",document:{link:docUrl,filename,caption}};
  const res=await postJSON(url,payload,{Authorization:`Bearer ${process.env.WHATSAPP_ACCESS_TOKEN!}`});
  return ok({sent:true,res});
}catch(e:any){return fail(e.message,500);}}'

# Telegram Video
put "$MKT/telegram/send-video/route.ts" 'import { ok, fail, assertEnv } from "../../util";
export async function POST(req:Request){try{
  assertEnv(["TELEGRAM_BOT_TOKEN"]); const {chatId,videoUrl,caption=""}=await req.json();
  const cid=chatId||process.env.TELEGRAM_CHAT_ID; if(!cid||!videoUrl) return fail("Required: videoUrl (+ chatId or TELEGRAM_CHAT_ID)");
  const url=`https://api.telegram.org/bot${process.env.TELEGRAM_BOT_TOKEN}/sendVideo`;
  const form=new URLSearchParams({chat_id:String(cid),video:videoUrl,caption,parse_mode:"HTML"});
  const r=await fetch(url,{method:"POST",body:form}); const j=await r.json();
  if(!j.ok) throw new Error(JSON.stringify(j)); return ok({sent:true});
}catch(e:any){return fail(e.message,500);}}'

# Instagram Carousel
put "$MKT/instagram/publish-carousel/route.ts" 'import { ok, fail, assertEnv, postJSON } from "../../util";
export async function POST(req:Request){try{
  assertEnv(["IG_USER_ID","IG_ACCESS_TOKEN"]); const {imageUrls=[],caption=""}=await req.json();
  if(!Array.isArray(imageUrls)||imageUrls.length<2) return fail("imageUrls[] (>=2) required");
  const base=`https://graph.facebook.com/v19.0/${process.env.IG_USER_ID}`; const token=process.env.IG_ACCESS_TOKEN!;
  const children:string[]=[];
  for(const u of imageUrls.slice(0,10)){ const {id}=await postJSON(`${base}/media?access_token=${token}`,{image_url:u}); if(!id) throw new Error("child fail"); children.push(id); }
  const {id:container_id}=await postJSON(`${base}/media?access_token=${token}`,{media_type:"CAROUSEL",caption,children:children.join(",")});
  if(!container_id) throw new Error("container fail");
  const res=await postJSON(`${base}/media_publish?access_token=${token}`,{creation_id:container_id});
  return ok({published:true,res});
}catch(e:any){return fail(e.message,500);}}'

# Upload Drive (محلي مبدئيًا)
put "$MKT/upload-drive/route.ts" 'import { ok, fail } from "../util"; import { writeFile, mkdir } from "fs/promises";
export async function POST(req:Request){try{
  const {name="upload.txt",content=""}=await req.json(); const dir=`${process.cwd()}/../../../../services/marketing/exports`;
  await mkdir(dir,{recursive:true}); const path=`${dir}/${name}`; await writeFile(path,content,"utf8"); return ok({saved:path});
}catch(e:any){return fail(e.message,500);}}'

# Weekly Report
put "$MKT/report/weekly/route.ts" 'import { ok, fail } from "../../util"; import { readFile, readdir, stat, mkdir, writeFile } from "fs/promises";
export async function GET(){try{
  const base=`${process.cwd()}/../../../../services/marketing`; const exportsDir=`${base}/exports`; const leads=`${base}/leads.csv`;
  await mkdir(`${base}/reports`,{recursive:true});
  const expFiles = await readdir(exportsDir).catch(()=>[]);
  const sizes:any={}; for(const f of expFiles){const s=await stat(`${exportsDir}/${f}`).catch(()=>null); if(s) sizes[f]=s.size;}
  const leadRows=(await readFile(leads,"utf8").catch(()=> "full_name,email,phone\n")).trim().split(/\r?\n/);
  const totalLeads=Math.max(0, leadRows.length-1);
  const report={generatedAt:new Date().toISOString(), totalLeads, exportFiles:expFiles, sizes};
  const name=`weekly-${new Date().toISOString().slice(0,10)}.json`;
  await writeFile(`${base}/reports/${name}`, JSON.stringify(report,null,2));
  return ok(report);
}catch(e:any){return fail(e.message,500);}}'

# ===== Dashboard patch (adds new buttons) =====
DASH="$APP/dashboard/marketing/page.tsx"
if grep -q "Instagram Video" "$DASH" 2>/dev/null; then
  # append a small block with new buttons if not present
  if ! grep -q "WhatsApp Document" "$DASH"; then
    cat >> "$DASH" <<'TSX'

{/* Extra Messaging */}
<div className="grid grid-cols-2 md:grid-cols-3 gap-3">
  <button onClick={()=>jpost("/api/marketing/whatsapp/document",{to:prompt("To?")||"",docUrl:prompt("Doc URL?")||"",filename:prompt("Filename?")||"file.pdf"})}
    className="bg-emerald-900 text-white rounded-lg py-2 px-3">WhatsApp Document</button>
  <button onClick={()=>jpost("/api/marketing/telegram/send-video",{videoUrl:prompt("Telegram video URL?")||""})}
    className="bg-sky-800 text-white rounded-lg py-2 px-3">Telegram Video</button>
  <button onClick={()=>jpost("/api/marketing/instagram/publish-carousel",{imageUrls:(prompt("Carousel URLs (comma)")||"").split(",").map(s=>s.trim()).filter(Boolean),caption:prompt("Caption?")||""})}
    className="bg-pink-800 text-white rounded-lg py-2 px-3">Instagram Carousel</button>
  <button onClick={()=>jpost("/api/marketing/upload-drive",{name:prompt("File name?")||"note.txt",content:prompt("Content?")||""})}
    className="bg-indigo-700 text-white rounded-lg py-2 px-3">Upload (local)</button>
  <a className="bg-gray-700 text-white rounded-lg py-2 px-3 text-center" href="/api/marketing/report/weekly">عرض تقرير أسبوعي</a>
</div>
TSX
  fi
fi

# ===== Cron helper =====
mkdir -p "$ROOT/scripts"
cat > "$ROOT/scripts/cron-marketing-report.sh" <<'SH'
#!/usr/bin/env bash
set -euo pipefail
OUT="$HOME/Aqario/services/marketing/reports"
mkdir -p "$OUT"
curl -fsS http://localhost:3000/api/marketing/report/weekly -o /dev/null || true
echo "[cron] weekly report hit at $(date)"
SH
chmod +x "$ROOT/scripts/cron-marketing-report.sh"

say "Restart web & api"
pm2 restart aqario-web || true
pm2 restart aqario-api || true
pm2 save || true

say "Done. New endpoints:"
echo " - POST /api/marketing/whatsapp/document"
echo " - POST /api/marketing/telegram/send-video"
echo " - POST /api/marketing/instagram/publish-carousel"
echo " - POST /api/marketing/upload-drive"
echo " - GET  /api/marketing/report/weekly"

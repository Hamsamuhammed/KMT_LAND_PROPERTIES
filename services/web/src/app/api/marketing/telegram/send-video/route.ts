import { ok, fail, assertEnv } from "../../util";
export async function POST(req:Request){try{
  assertEnv(["TELEGRAM_BOT_TOKEN"]); const {chatId,videoUrl,caption=""}=await req.json();
  const cid=chatId||process.env.TELEGRAM_CHAT_ID; if(!cid||!videoUrl) return fail("Required: videoUrl (+ chatId or TELEGRAM_CHAT_ID)");
  const url=`https://api.telegram.org/bot${process.env.TELEGRAM_BOT_TOKEN}/sendVideo`;
  const form=new URLSearchParams({chat_id:String(cid),video:videoUrl,caption,parse_mode:"HTML"});
  const r=await fetch(url,{method:"POST",body:form}); const j=await r.json();
  if(!j.ok) throw new Error(JSON.stringify(j)); return ok({sent:true});
}catch(e:any){return fail(e.message,500);}}

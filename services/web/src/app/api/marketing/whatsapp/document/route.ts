import { ok, fail, assertEnv, postJSON } from "../../util";
export async function POST(req:Request){try{
  assertEnv(["WHATSAPP_ACCESS_TOKEN","WHATSAPP_PHONE_NUMBER_ID"]);
  const {to,docUrl,filename="file.pdf",caption=""}=await req.json();
  if(!to||!docUrl) return fail("Required: to, docUrl");
  const url=`https://graph.facebook.com/v19.0/${process.env.WHATSAPP_PHONE_NUMBER_ID}/messages`;
  const payload={messaging_product:"whatsapp",to,type:"document",document:{link:docUrl,filename,caption}};
  const res=await postJSON(url,payload,{Authorization:`Bearer ${process.env.WHATSAPP_ACCESS_TOKEN!}`});
  return ok({sent:true,res});
}catch(e:any){return fail(e.message,500);}}

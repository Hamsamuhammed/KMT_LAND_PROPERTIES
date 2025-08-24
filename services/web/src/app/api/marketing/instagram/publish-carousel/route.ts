import { ok, fail, assertEnv, postJSON } from "../../util";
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
}catch(e:any){return fail(e.message,500);}}

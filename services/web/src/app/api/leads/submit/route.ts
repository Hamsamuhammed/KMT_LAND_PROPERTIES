import { ok, fail } from "../../marketing/util";
export async function POST(req:Request){
  try{
    const lead = await req.json();
    if(!lead?.phone && !lead?.email) return fail("Required: phone or email");
    console.log("[Lead] new:", lead);
    return ok({received:true});
  }catch(e:any){ return fail(e.message, 500); }
}

import { NextResponse } from "next/server";
export async function GET(){
  const r=await fetch(`${process.env.NEXT_PUBLIC_BASE_URL||""}/api/status/json`,{cache:"no-store"}).catch(()=>null);
  if(!r||!r.ok) return NextResponse.json({ok:false,error:"status not available"},{status:503});
  const j=await r.json();
  const buf=Buffer.from(JSON.stringify(j,null,2),"utf-8");
  return new NextResponse(buf,{headers:{
    "Content-Type":"application/json; charset=utf-8",
    "Content-Disposition":`attachment; filename="status.json"`
  }});
}

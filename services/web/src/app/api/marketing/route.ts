import { NextResponse } from "next/server";
import { spawn } from "child_process";
import path from "path";

function runPy(script:string){
  return new Promise<{out:string,err:string,code:number}>(resolve=>{
    const c=spawn("python3",[script]);
    let out="",err="";
    c.stdout.on("data",d=>out+=d);
    c.stderr.on("data",d=>err+=d);
    c.on("close",code=>resolve({out,err,code:code??0}));
  });
}

export async function POST(req:Request){
  const {searchParams}=new URL(req.url);
  const action=(searchParams.get("action")||"facebook").toLowerCase();
  const root=process.env.AQARIO_ROOT||process.cwd();
  const map:Record<string,string>={
    facebook: "services/marketing/facebook_sync.py",
    sheets: "services/marketing/google_sheets.py",
    retargeting: "services/marketing/retargeting_export.py",
    snapchat: "services/marketing/snapchat_sync.py",
  };
  const script=map[action];
  if(!script) return NextResponse.json({ok:false,error:"unknown action"});
  const {code,out,err}=await runPy(path.join(root,script));
  return NextResponse.json({ok:code===0,out,err});
}

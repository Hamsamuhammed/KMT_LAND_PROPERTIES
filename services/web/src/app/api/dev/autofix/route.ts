import { NextResponse } from "next/server";
import { spawn } from "child_process";
import path from "path";

function run(cmd:string,args:string[],cwd:string){
  return new Promise<{out:string,err:string,code:number}>(resolve=>{
    const c=spawn(cmd,args,{cwd});
    let out="",err="";
    c.stdout.on("data",d=>out+=d);
    c.stderr.on("data",d=>err+=d);
    c.on("close",code=>resolve({out,err,code:code??0}));
  });
}

export async function POST(req:Request){
  const {searchParams}=new URL(req.url);
  const op=(searchParams.get("op")||"autofix").toLowerCase();
  const root=process.env.AQARIO_ROOT||process.cwd();
  const map:Record<string,string>={
    "autofix": "scripts/cursor_autofix.sh",
    "checks": "scripts/run_all_checks.sh",
  };
  const script=map[op]||map["autofix"];
  const {code,out,err}=await run("bash",[script],root);
  return NextResponse.json({ok:code===0,out,err});
}

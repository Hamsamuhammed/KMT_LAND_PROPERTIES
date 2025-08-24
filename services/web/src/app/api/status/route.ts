import { NextResponse } from "next/server";
import { spawn } from "child_process";
import path from "path";
function run(cmd:string,args:string[],cwd:string){
  return new Promise<{out:string,code:number}>((resolve)=>{
    const p = spawn(cmd,args,{cwd});
    let out=""; p.stdout.on("data",d=>out+=d); p.stderr.on("data",d=>out+=d);
    p.on("close",code=>resolve({out,code:code??0}));
  });
}
export async function GET(){
  const root = process.env.AQARIO_ROOT || process.cwd();
  const script = path.join(root,"scripts/project_status.sh");
  const {out,code} = await run("bash",[script],root);
  return new NextResponse(out, { status: code===0?200:500, headers: {"Content-Type":"text/plain; charset=utf-8"}});
}

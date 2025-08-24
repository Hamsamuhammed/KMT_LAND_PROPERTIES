import { NextResponse } from "next/server";
import { spawn } from "child_process";
import fs from "fs";
import path from "path";

export async function POST(req: Request){
  const root = process.env.AQARIO_ROOT || process.cwd();
  const token = process.env.RUN_ALL_TOKEN || "";
  const auth  = req.headers.get("authorization") || "";

  if(!token) return NextResponse.json({ok:false,error:"RUN_ALL_TOKEN not set"},{status:500});
  if(!auth.startsWith("Bearer ") || auth.slice(7)!==token){
    return NextResponse.json({ok:false,error:"Unauthorized"},{status:401});
  }

  const logsDir = path.join(root,"logs");
  fs.mkdirSync(logsDir,{recursive:true});
  const stamp=new Date().toISOString().replace(/[:.]/g,"-");
  const logFile=path.join(logsDir,`run-all-${stamp}.log`);

  const script = fs.existsSync(path.join(root,"scripts","run_everything.sh"))
    ? "bash -lc './scripts/run_everything.sh'"
    : "bash -lc 'pm2 restart aqario-api||true; pm2 restart aqario-web||true; pm2 save'";

  const child=spawn("bash",["-lc",`${script} |& tee '${logFile}'`],{cwd:root,detached:true});
  child.unref();

  return NextResponse.json({ok:true,started:true,log:logFile});
}

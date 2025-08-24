import { NextResponse } from "next/server";
import { spawn } from "child_process";
import path from "path";

function run(cmd:string,args:string[],cwd:string){
  return new Promise<{out:string,err:string,code:number}>((resolve)=>{
    const p = spawn(cmd, args, { cwd });
    let out = "", err = "";
    p.stdout.on("data", d => out += d);
    p.stderr.on("data", d => err += d);
    p.on("close", code => resolve({ out, err, code: code ?? 0 }));
  });
}

export async function POST() {
  const root = process.env.AQARIO_ROOT || process.cwd();
  const script = path.join(root, "scripts/run_everything.sh");
  const { code, out, err } = await run("bash", [script], root);
  return NextResponse.json({ ok: code === 0, out, err });
}

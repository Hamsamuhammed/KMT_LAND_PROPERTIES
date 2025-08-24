import { NextResponse } from "next/server";
import { spawn } from "child_process";
import path from "path";
import process from "process";

export async function POST(req: Request) {
  try {
    const { searchParams } = new URL(req.url);
    const target = searchParams.get("target") || "facebook";
    const projectRoot = process.env.AQARIO_ROOT || process.cwd();

    let script: string;
    if (target === "snapchat") {
      script = path.join(projectRoot, "services/marketing/snapchat_sync.py");
    } else if (target === "sheet" || target === "sheets") {
      script = path.join(projectRoot, "services/marketing/google_sheets_sync.py");
    } else if (target === "sheet-export") {
      script = path.join(projectRoot, "services/marketing/google_sheets_export.py");
    } else if (target === "meta") {
      script = path.join(projectRoot, "services/marketing/meta_sync.py");
    } else if (target === "snap-api") {
      script = path.join(projectRoot, "services/marketing/snapchat_sync_api.py");
    } else {
      script = path.join(projectRoot, "services/marketing/facebook_sync.py");
    }

    const env = { ...process.env };
    const child = spawn("python3", [script], { cwd: projectRoot, env });

    let out = ""; let err = "";
    child.stdout.on("data", d => out += d.toString());
    child.stderr.on("data", d => err += d.toString());
    await new Promise((resolve) => child.on("close", resolve));

    if (err.trim()) return NextResponse.json({ ok:false, error:err.trim(), raw:out.trim() }, {status:500});
    return NextResponse.json({ ok:true, raw: out.trim() });
  } catch(e:any){
    return NextResponse.json({ ok:false, error: e?.message||"failed" }, {status:500});
  }
}

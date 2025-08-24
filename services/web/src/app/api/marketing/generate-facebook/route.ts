import { ok, fail } from "../util";
import { readFile, writeFile, mkdir } from "fs/promises";
import { dirname } from "path";

export async function POST(){
  try{
    const base = `${process.cwd()}/../../../../services/marketing`;
    const src  = `${base}/leads.csv`;
    const outDir = `${base}/exports`;
    const out = `${outDir}/facebook_audience.csv`;
    await mkdir(outDir, { recursive:true });
    const csv = await readFile(src, "utf8");
    // Facebook-friendly: keep header or normalize if needed
    const lines = csv.trim().split(/\r?\n/);
    const header = lines.shift()!;
    const normalized = [header, ...lines].join("\n");
    await writeFile(out, normalized, "utf8");
    return ok({ saved: out });
  }catch(e:any){ return fail(`Generate FB CSV: ${e.message}`, 500); }
}

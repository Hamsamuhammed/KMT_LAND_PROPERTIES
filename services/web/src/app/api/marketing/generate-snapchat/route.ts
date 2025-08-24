import { ok, fail } from "../util";
import { readFile, writeFile, mkdir } from "fs/promises";
export async function POST(){
  try{
    const base = `${process.cwd()}/../../../../services/marketing`;
    const src  = `${base}/leads.csv`;
    const outDir = `${base}/exports`;
    const out = `${outDir}/snapchat_audience.csv`;
    await mkdir(outDir, { recursive:true });
    const csv = await readFile(src, "utf8");
    // Transform -> email,phone,name only
    const rows = csv.trim().split(/\r?\n/).map(l=>l.split(","));
    const head = rows.shift()!;
    const H = (k:string)=> head.indexOf(k);
    const iName=H("full_name"), iEmail=H("email"), iPhone=H("phone");
    const outRows = ["email,phone,name", ...rows.map(r=>`${r[iEmail]||""},${r[iPhone]||""},${(r[iName]||"").replace(/,/g," ")}`)];
    await writeFile(out, outRows.join("\n"), "utf8");
    return ok({ saved: out });
  }catch(e:any){ return fail(`Generate SC CSV: ${e.message}`, 500); }
}

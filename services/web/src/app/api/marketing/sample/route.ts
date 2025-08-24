import { ok, fail } from "../util";
import { writeFile } from "fs/promises";
export async function POST(){
  try{
    const path = process.env.MARKETING_LEADS_PATH || `${process.cwd()}/../../../../services/marketing/leads.csv`;
    const rows = [
      "full_name,email,phone,country,city,tag",
      "Sara Ali,sara@example.com,201001112233,EG,Cairo,buyer",
      "Mohamed Zaki,mzaki@example.com,966500112233,SA,Riyadh,investor"
    ].join("\n");
    await writeFile(path, rows, "utf8");
    return ok({ path });
  }catch(e:any){ return fail(e.message,500); }
}

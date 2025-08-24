import { spawnSync } from "node:child_process";

export const runtime = "nodejs";

function ok(params: URLSearchParams) {
  const t = process.env.ADMIN_TOKEN;
  return !t || params.get("token") === t;
}

export async function POST(req: Request) {
  const url = new URL(req.url);
  if (!ok(url.searchParams)) return new Response("Unauthorized", { status: 401 });

  const cmd = `
set -e
pm2 restart aqario-api || pm2 start npm --name aqario-api --cwd "$HOME/Aqario/services/api" -- run dev
pm2 restart aqario-web || pm2 start npm --name aqario-web --cwd "$HOME/Aqario/services/web" -- run dev
pm2 save
`;
  const out = spawnSync("bash", ["-lc", cmd], { encoding: "utf8" });
  return new Response(out.stdout + out.stderr, { headers: { "Content-Type": "text/plain; charset=utf-8" } });
}

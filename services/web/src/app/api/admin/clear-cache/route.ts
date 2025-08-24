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
rm -rf "$HOME/Aqario/services/web/.next" "$HOME/Aqario/services/web/node_modules/.cache" 2>/dev/null || true
rm -rf "$HOME/Aqario/services/api/dist" 2>/dev/null || true
pm2 save
`;
  const out = spawnSync("bash", ["-lc", cmd], { encoding: "utf8" });
  return new Response(out.stdout + out.stderr, { headers: { "Content-Type": "text/plain; charset=utf-8" } });
}

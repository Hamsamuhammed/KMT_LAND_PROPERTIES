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
chmod -R u+rwX,go-rwx "$HOME/Aqario"
find "$HOME/Aqario" -type f -name "*.sh" -exec chmod +x {} +
find "$HOME/Aqario/scripts" -type f -exec chmod +x {} + 2>/dev/null || true
`;
  const out = spawnSync("bash", ["-lc", cmd], { encoding: "utf8" });
  return new Response(out.stdout + out.stderr, { headers: { "Content-Type": "text/plain; charset=utf-8" } });
}

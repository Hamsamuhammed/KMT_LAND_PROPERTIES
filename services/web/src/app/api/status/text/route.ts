export const runtime = "nodejs";

export async function GET() {
  // Simple human-friendly status (web ok if this route works)
  const lines: string[] = [];
  lines.push(`[WEB] ok=true`);
  lines.push(`[TIME] ${new Date().toISOString()}`);

  // Try API directly
  try {
    const r = await fetch("http://localhost:4000/api/health", { cache: "no-store" });
    lines.push(`[API] status=${r.status}`);
    if (r.ok) {
      const j = await r.json();
      lines.push(`[API.json] ${JSON.stringify(j)}`);
    }
  } catch (e) {
    lines.push(`[API] error=${(e as Error).message}`);
  }

  // Try proxy (/api/health on web)
  try {
    const r2 = await fetch(`${process.env.NEXT_PUBLIC_BASE_URL ?? ""}/api/health`, { cache: "no-store" }).catch(() =>
      fetch("http://localhost:3000/api/health", { cache: "no-store" }),
    );
    lines.push(`[PROXY] status=${r2?.status ?? "none"}`);
    if (r2?.ok) {
      const j2 = await r2.json();
      lines.push(`[PROXY.json] ${JSON.stringify(j2)}`);
    }
  } catch (e) {
    lines.push(`[PROXY] error=${(e as Error).message}`);
  }

  return new Response(lines.join("\n"), { headers: { "Content-Type": "text/plain; charset=utf-8" } });
}

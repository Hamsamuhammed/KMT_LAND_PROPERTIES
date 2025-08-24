export const runtime = "nodejs";

export async function GET() {
  const out: any = {
    web: { ok: true, time: new Date().toISOString() },
  };

  try {
    const r = await fetch("http://localhost:4000/api/health", { cache: "no-store" });
    out.api = { ok: r.ok, status: r.status, body: r.ok ? await r.json() : null };
  } catch (e) {
    out.api = { ok: false, error: (e as Error).message };
  }

  try {
    const r2 =
      (await fetch(`${process.env.NEXT_PUBLIC_BASE_URL ?? ""}/api/health`, { cache: "no-store" }).catch(() => null)) ||
      (await fetch("http://localhost:3000/api/health", { cache: "no-store" }).catch(() => null));
    out.proxy = { ok: !!r2?.ok, status: r2?.status ?? null, body: r2?.ok ? await r2.json() : null };
  } catch (e) {
    out.proxy = { ok: false, error: (e as Error).message };
  }

  return Response.json(out, { headers: { "Cache-Control": "no-store" } });
}

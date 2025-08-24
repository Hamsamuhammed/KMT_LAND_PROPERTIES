import { verifyFacebookSignature, ok, fail } from "../../util";

/** Facebook/WhatsApp webhook verify (GET) */
export async function GET(req: Request) {
  const u = new URL(req.url);
  const mode = u.searchParams.get("hub.mode");
  const token = u.searchParams.get("hub.verify_token");
  const challenge = u.searchParams.get("hub.challenge") || "";
  if (mode === "subscribe" && token === process.env.FB_WEBHOOK_VERIFY_TOKEN) {
    return new Response(challenge, { status: 200 });
  }
  return new Response("Verify token mismatch", { status: 403 });
}

/** Facebook/WhatsApp webhook delivery (POST) */
export async function POST(req: Request) {
  try {
    const raw = await req.text();
    const sig = (req.headers.get("x-hub-signature") || req.headers.get("x-hub-signature-256")) as string | null;
    if (!verifyFacebookSignature(raw, sig)) return fail("Invalid signature", 403);
    console.log("[FB Webhook]", raw);
    return ok({ received: true });
  } catch (e:any) {
    return fail(e.message, 500);
  }
}

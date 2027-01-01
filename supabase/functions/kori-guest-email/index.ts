// Emails a guest when the Kori admin confirms or cancels their table.
// Called by admin.html with { id } after the status is saved.
//
// It reads and updates the booking with the caller's own login, so the database rules decide
// who may use it: anyone except the Kori admin finds no booking and nothing is sent.
// Each confirmation or cancellation is emailed once (kori_bookings.guest_emailed).
//
// Secrets (Supabase dashboard > Edge Functions > Secrets):
//   KORI_RESEND_API_KEY  the Resend key, shared with kori-alert
//   KORI_GUEST_FROM      optional, default "Köri Studio <bookings@koristudio.org>"
//   KORI_GUEST_REPLY_TO  optional inbox for guests' replies, default the first KORI_ALERT_TO address
import { createClient } from "jsr:@supabase/supabase-js@2";

const CORS = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};
const reply = (status: number, result: string) => Response.json({ result }, { status, headers: CORS });
const esc = (v: unknown) => String(v ?? "").replace(/[&<>"']/g, (c) => `&#${c.charCodeAt(0)};`);
const oneLine = (v: unknown) => String(v ?? "").replace(/\s+/g, " ").trim();
const EMAIL = /^[^\s@,;<>]+@[^\s@,;<>]+\.[^\s@,;<>]+$/;

// deno-lint-ignore no-explicit-any
function compose(b: Record<string, any>) {
  const day = new Date(`${b.booking_date}T12:00:00Z`).toLocaleDateString("en-GB", {
    weekday: "long", day: "numeric", month: "long", year: "numeric", timeZone: "UTC",
  });
  const ok = b.status === "confirmed";
  const heading = ok ? "Your table is confirmed" : "Your booking has been cancelled";
  const intro = ok
    ? "We look forward to seeing you."
    : "We're sorry, this table booking is cancelled. Please message us if you'd like another time.";
  const rows = [["Date", day], ["Time", b.booking_time], ["Guests", String(b.guests)],
    ["Seating", b.area === "No preference" ? "" : b.area], ["Reference", b.id],
    ["Address", ok ? "16 Francis Warren, Ilanda, Bulawayo" : ""]].filter(([, v]) => v);
  const name = oneLine(b.name);
  const html = `<div style="font-family:Arial,sans-serif;color:#2F3D1C;max-width:520px;font-size:15px;line-height:1.5">
<h1 style="font-size:20px;margin:0 0 12px">${heading}</h1><p style="margin:0 0 16px">Hi ${esc(name)}. ${esc(intro)}</p>
<table style="border-collapse:collapse;width:100%">${
    rows.map(([k, v]) =>
      `<tr><td style="padding:8px 12px 8px 0;border-bottom:1px solid #ddd;color:#5d6750">${k}</td><td style="padding:8px 0;border-bottom:1px solid #ddd">${esc(v)}</td></tr>`
    ).join("")
  }</table>
<p style="margin:20px 0 0">${ok ? "Need to change something? " : ""}<a href="https://wa.me/263788436086" style="color:#4A5F2A">WhatsApp us on +263 78 843 6086</a></p>
<p style="margin:16px 0 0">Köri Studio</p></div>`;
  const text = `${heading}\n\nHi ${name}. ${intro}\n\n${rows.map(([k, v]) => `${k}: ${v}`).join("\n")}\n\nWhatsApp: +263 78 843 6086\nKöri Studio`;
  return { subject: `${heading} - Köri Studio (${b.id})`, html, text };
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: CORS });
  if (req.method !== "POST") return reply(405, "method not allowed");
  let id = "";
  try {
    id = String((await req.json()).id);
  } catch { /* rejected below */ }
  if (!/^KB-[A-Z0-9]{6}$/.test(id)) return reply(400, "bad request");

  const key = Deno.env.get("KORI_RESEND_API_KEY");
  if (!key) return reply(503, "not configured");

  const db = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_ANON_KEY")!, {
    global: { headers: { Authorization: req.headers.get("Authorization") ?? "" } },
    auth: { persistSession: false },
  });
  const { data: b, error } = await db.from("kori_bookings").select("*").eq("id", id).maybeSingle();
  if (error) {
    console.error("Could not read", id, error.message);
    return reply(500, "failed");
  }
  if (!b) return reply(404, "not found");
  if (b.status !== "confirmed" && b.status !== "cancelled") return reply(409, "nothing to send");
  if (Date.parse(`${b.booking_date}T${b.booking_time}:00+02:00`) < Date.now()) return reply(409, "booking has passed");
  const to = String(b.email ?? "").trim();
  if (!EMAIL.test(to)) return reply(422, "no email address");

  // Claim this status first, so two taps can never send two emails
  const { data: claimed, error: claimError } = await db.from("kori_bookings")
    .update({ guest_emailed: b.status }).eq("id", id).eq("status", b.status)
    .or(`guest_emailed.is.null,guest_emailed.neq.${b.status}`).select("id");
  if (claimError) {
    console.error("Could not claim", id, claimError.message);
    return reply(500, "failed");
  }
  if (!claimed.length) return reply(200, "already sent");

  try {
    const replyTo = (Deno.env.get("KORI_GUEST_REPLY_TO") || Deno.env.get("KORI_ALERT_TO") || "").split(",")[0].trim();
    const res = await fetch("https://api.resend.com/emails", {
      method: "POST",
      headers: {
        Authorization: `Bearer ${key}`,
        "Content-Type": "application/json",
        "Idempotency-Key": `guest-${id}-${b.status}-${Date.parse(b.updated_at)}`,
      },
      body: JSON.stringify({
        from: Deno.env.get("KORI_GUEST_FROM") || "Köri Studio <bookings@koristudio.org>",
        to: [to],
        ...(replyTo ? { reply_to: replyTo } : {}),
        ...compose(b),
      }),
      signal: AbortSignal.timeout(15000),
    });
    if (!res.ok) throw new Error(`Resend ${res.status}: ${await res.text()}`);
    return reply(200, "sent");
  } catch (e) {
    console.error("Guest email failed for", id, e instanceof Error ? e.message : e);
    await db.from("kori_bookings").update({ guest_emailed: b.guest_emailed }).eq("id", id); // lets it be retried
    return reply(502, "failed");
  }
});

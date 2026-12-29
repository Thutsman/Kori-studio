// Emails the Kori admin when a table booking or takeaway order is saved.
// Called by a database trigger (see _email_alerts.sql) with { table, id }.
//
// The URL is public, but a caller can only name a row: the function reads the row itself,
// and each row is alerted once, only within a day of being created.
//
// Secrets (Supabase dashboard > Edge Functions > Secrets):
//   KORI_RESEND_API_KEY  the Resend key
//   KORI_ALERT_TO        who gets the alerts (comma-separated for several)
//   KORI_ALERT_FROM      optional, e.g. "Kori Studio <bookings@yourdomain>", once verified in Resend
import { createClient } from "jsr:@supabase/supabase-js@2";

const ADMIN_URL = "https://kori-studio.vercel.app/admin.html";
const ID_FORMAT: Record<string, RegExp> = {
  kori_bookings: /^KB-[A-Z0-9]{6}$/,
  kori_orders: /^KS-[A-Z0-9]{1,12}$/,
};

type Item = { qty?: number; name?: string; price?: number };
// deno-lint-ignore no-explicit-any
type Row = Record<string, any>;

const esc = (v: unknown) =>
  String(v ?? "").replace(/[&<>"']/g, (c) => `&#${c.charCodeAt(0)};`);
const oneLine = (v: unknown) => String(v ?? "").replace(/\s+/g, " ").trim().slice(0, 80);
const money = (v: unknown) => `$${Number(v || 0).toFixed(2)}`;
const itemLines = (items: unknown) =>
  (Array.isArray(items) ? items as Item[] : []).slice(0, 80)
    .map((i) => `${i.qty ?? 1} × ${i.name} (${money(Number(i.price) * (i.qty ?? 1))})`);
const niceDate = (iso: string) =>
  new Date(`${iso}T12:00:00Z`).toLocaleDateString("en-GB", {
    weekday: "short", day: "numeric", month: "short", year: "numeric", timeZone: "UTC",
  });

function compose(table: string, r: Row) {
  const items = itemLines(r.items);
  const booking = table === "kori_bookings";
  const name = booking ? r.name : r.customer_name;
  const phone = booking ? r.phone : r.customer_phone;
  const heading = booking ? "New table request" : "New takeaway order";
  const subject = booking
    ? `Table request: ${oneLine(name)}, ${r.guests} ${r.guests === 1 ? "guest" : "guests"}, ${niceDate(r.booking_date)} ${r.booking_time}`
    : `Takeaway order: ${oneLine(name)}, pickup ${oneLine(r.pickup_time) || "not given"}, ${money(r.total)}`;
  const rows: [string, string][] = booking
    ? [["Date", `${niceDate(r.booking_date)}, ${r.booking_time}`], ["Guests", String(r.guests)], ["Seating", r.area],
      ["Name", name], ["Phone", phone], ["Email", r.email], ["Occasion", r.occasion],
      ["Order ahead", items.join("\n")], ["Total", items.length ? money(r.total) : ""], ["Notes", r.notes], ["Reference", r.id]]
    : [["Pickup", r.pickup_time], ["Name", name], ["Phone", phone], ["Items", items.join("\n")],
      ["Total", money(r.total)], ["Notes", r.notes], ["Order", r.id]];
  const shown = rows.filter(([, v]) => v);
  const wa = `https://wa.me/${String(phone).replace(/\D/g, "")}`;
  const next = booking ? "Confirm or decline it in admin, then message the guest." : "Confirm it in admin, then message the customer.";

  const html = `<div style="font-family:Arial,sans-serif;color:#2F3D1C;max-width:520px;font-size:15px;line-height:1.5">
<h1 style="font-size:20px;margin:0 0 4px">${heading}</h1><p style="margin:0 0 16px">${next}</p>
<table style="border-collapse:collapse;width:100%">${
    shown.map(([k, v]) =>
      `<tr><td style="padding:8px 12px 8px 0;border-bottom:1px solid #ddd;vertical-align:top;color:#5d6750;white-space:nowrap">${k}</td><td style="padding:8px 0;border-bottom:1px solid #ddd">${esc(v).replace(/\n/g, "<br>")}</td></tr>`
    ).join("")
  }</table>
<p style="margin:20px 0"><a href="${ADMIN_URL}" style="background:#4A5F2A;color:#fff;padding:12px 18px;text-decoration:none;border-radius:3px;display:inline-block">Open admin</a>
&nbsp; <a href="${wa}" style="color:#4A5F2A">WhatsApp ${esc(oneLine(name))}</a></p></div>`;
  const text = `${heading}\n${next}\n\n${shown.map(([k, v]) => `${k}: ${v}`).join("\n")}\n\nAdmin: ${ADMIN_URL}\nWhatsApp: ${wa}`;
  return { subject, html, text };
}

const reply = (status: number, result: string) => Response.json({ result }, { status });

Deno.serve(async (req) => {
  if (req.method !== "POST") return reply(405, "method not allowed");
  let table = "", id = "";
  try {
    const body = await req.json();
    table = String(body.table);
    id = String(body.id);
  } catch { /* rejected below */ }
  if (!Object.hasOwn(ID_FORMAT, table) || !ID_FORMAT[table].test(id)) return reply(400, "bad request");

  const key = Deno.env.get("KORI_RESEND_API_KEY");
  const to = (Deno.env.get("KORI_ALERT_TO") ?? "").split(",").map((s) => s.trim()).filter(Boolean);
  if (!key || !to.length) {
    console.warn("Alerts are off: set KORI_RESEND_API_KEY and KORI_ALERT_TO");
    return reply(503, "not configured");
  }

  const db = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!);
  // Claim the row first, so two calls can never send two emails
  const { data: row, error } = await db.from(table)
    .update({ alerted_at: new Date().toISOString() })
    .eq("id", id).is("alerted_at", null)
    .gt("created_at", new Date(Date.now() - 864e5).toISOString())
    .select("*").maybeSingle();
  if (error) {
    console.error("Could not read", table, id, error.message);
    return reply(500, "failed");
  }
  if (!row) return reply(200, "nothing to send");

  try {
    const res = await fetch("https://api.resend.com/emails", {
      method: "POST",
      headers: { Authorization: `Bearer ${key}`, "Content-Type": "application/json", "Idempotency-Key": `${table}-${id}` },
      body: JSON.stringify({
        from: Deno.env.get("KORI_ALERT_FROM") || "Kori Studio <onboarding@resend.dev>",
        to,
        ...compose(table, row),
      }),
      signal: AbortSignal.timeout(15000),
    });
    if (!res.ok) throw new Error(`Resend ${res.status}: ${await res.text()}`);
    return reply(200, "sent");
  } catch (e) {
    console.error("Alert failed for", id, e instanceof Error ? e.message : e);
    await db.from(table).update({ alerted_at: null }).eq("id", id); // lets it be retried
    return reply(502, "failed");
  }
});

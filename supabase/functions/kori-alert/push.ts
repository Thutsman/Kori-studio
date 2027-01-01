// Phone notifications (Web Push) for the installed admin app. Tables: see _push_notifications.sql.
import webpush from "npm:web-push@3.6.7";

// deno-lint-ignore no-explicit-any
type Db = any;
type Sub = { endpoint: string; p256dh: string; auth: string };
export type Note = { title: string; body: string; tag: string; url: string };

// Creates the signing keys the first time they are needed
export async function pushKeys(db: Db): Promise<{ public_key: string; private_key: string }> {
  const read = () => db.from("kori_push_keys").select("public_key, private_key").maybeSingle();
  let { data, error } = await read();
  if (!error && !data) {
    const k = webpush.generateVAPIDKeys();
    // If two calls arrive together, the first pair saved wins and both read it back
    await db.from("kori_push_keys").insert({ public_key: k.publicKey, private_key: k.privateKey });
    ({ data, error } = await read());
  }
  if (error || !data) throw new Error(`Push keys: ${error?.message ?? "missing"}`);
  return data;
}

export async function pushTo(db: Db, subs: Sub[], note: Note): Promise<number> {
  if (!subs.length) return 0;
  const keys = await pushKeys(db);
  const sent = await Promise.all(subs.map(async (s) => {
    try {
      const r = webpush.generateRequestDetails(
        { endpoint: s.endpoint, keys: { p256dh: s.p256dh, auth: s.auth } },
        JSON.stringify(note),
        {
          vapidDetails: { subject: "https://www.koristudio.org", publicKey: keys.public_key, privateKey: keys.private_key },
          TTL: 12 * 3600,
          urgency: "high",
        },
      );
      const headers = new Headers(r.headers as Record<string, string>);
      headers.delete("Content-Length");
      const res = await fetch(r.endpoint, {
        method: "POST", headers, body: new Uint8Array(r.body!), redirect: "error", signal: AbortSignal.timeout(10000),
      });
      await res.body?.cancel();
      // The app was removed or notifications were turned off on that phone
      if (res.status === 404 || res.status === 410) await db.from("kori_push_subs").delete().eq("endpoint", s.endpoint);
      if (!res.ok) console.warn("Notification refused:", res.status, new URL(s.endpoint).host);
      return res.ok;
    } catch (e) {
      console.error("Notification failed:", e instanceof Error ? e.message : e);
      return false;
    }
  }));
  return sent.filter(Boolean).length;
}

export async function pushAll(db: Db, note: Note): Promise<number> {
  const { data, error } = await db.from("kori_push_subs").select("endpoint, p256dh, auth").limit(50);
  if (error) throw new Error(`Push phones: ${error.message}`);
  return pushTo(db, data, note);
}

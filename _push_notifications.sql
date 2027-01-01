-- Phones that get a notification when a booking or takeaway order comes in.
-- Only the Kori admin login can add, see or remove them. The kori-alert function sends to them.
create table public.kori_push_subs (
  endpoint   text primary key check (endpoint ~ '^https://' and char_length(endpoint) <= 1000),
  p256dh     text not null check (char_length(p256dh) <= 200),
  auth       text not null check (char_length(auth) <= 100),
  created_at timestamptz not null default now()
);
alter table public.kori_push_subs enable row level security;
revoke all on public.kori_push_subs from anon, authenticated;
grant select, insert, update, delete on public.kori_push_subs to authenticated;
grant select, delete on public.kori_push_subs to service_role;
create policy "kori admin manages phones" on public.kori_push_subs for all to authenticated
  using ((select auth.jwt()->>'email') = 'admin@koristudio.co.zw')
  with check ((select auth.jwt()->>'email') = 'admin@koristudio.co.zw');

-- The key pair that signs notifications. kori-alert creates it on first use, and only it can read it.
create table public.kori_push_keys (
  id          boolean primary key default true check (id),
  public_key  text not null,
  private_key text not null
);
alter table public.kori_push_keys enable row level security;
revoke all on public.kori_push_keys from anon, authenticated;
grant select, insert on public.kori_push_keys to service_role;

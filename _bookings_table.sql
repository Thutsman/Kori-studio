-- Table bookings. Guests may only create a booking; only the Kori admin can read or update them.
create table public.kori_bookings (
  id           text primary key check (id ~ '^KB-[A-Z0-9]{6}$'),
  name         text not null check (char_length(btrim(name)) between 2 and 80),
  phone        text not null check (phone ~ '^\+\d{7,18}$'),
  email        text check (char_length(email) <= 120),
  booking_date date not null,
  booking_time text not null check (booking_time ~ '^([01]\d|2[0-3]):(00|30)$'),
  guests       int  not null check (guests between 1 and 60),
  area         text not null default 'No preference' check (char_length(area) <= 60),
  occasion     text check (char_length(occasion) <= 40),
  notes        text check (char_length(notes) <= 500),
  items        jsonb not null default '[]'::jsonb
               check (jsonb_typeof(items) = 'array' and pg_column_size(items) < 20000),
  total        numeric not null default 0 check (total >= 0),
  status       text not null default 'new'
               check (status in ('new','confirmed','seated','completed','no-show','cancelled')),
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now()
);
create index kori_bookings_date_idx on public.kori_bookings (booking_date, booking_time);

alter table public.kori_bookings enable row level security;

-- Guests cannot set status or timestamps: those columns are not granted to them.
revoke all on public.kori_bookings from anon, authenticated;
grant insert (id, name, phone, email, booking_date, booking_time, guests, area, occasion, notes, items, total)
  on public.kori_bookings to anon;
grant select, update on public.kori_bookings to authenticated;

create policy "public request booking" on public.kori_bookings for insert to anon
  with check (booking_date between (now() at time zone 'Africa/Harare')::date
                               and (now() at time zone 'Africa/Harare')::date + 365);
create policy "kori admin read bookings" on public.kori_bookings for select to authenticated
  using ((select auth.jwt()->>'email') = 'admin@koristudio.co.zw');
create policy "kori admin update bookings" on public.kori_bookings for update to authenticated
  using ((select auth.jwt()->>'email') = 'admin@koristudio.co.zw')
  with check ((select auth.jwt()->>'email') = 'admin@koristudio.co.zw');

alter publication supabase_realtime add table public.kori_bookings;

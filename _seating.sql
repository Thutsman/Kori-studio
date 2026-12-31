-- Seat counting for table bookings. Run after _bookings_table.sql.
-- Each booking holds its seats for 90 minutes from its start time.
-- Starting values only. Current seat numbers live in the table and are edited in the admin Seating tab.
create table public.kori_areas (
  name        text primary key check (char_length(btrim(name)) between 2 and 60),
  zone        text not null,
  description text not null default '',
  seats       int check (seats between 0 and 500),   -- null = not counted yet: requests are accepted and staff check
  bookable    boolean not null default true,
  sort_order  int not null default 0
);
alter table public.kori_areas enable row level security;
revoke all on public.kori_areas from anon, authenticated;
grant select on public.kori_areas to authenticated;
grant update (seats, bookable) on public.kori_areas to authenticated;
create policy "kori admin read areas" on public.kori_areas for select to authenticated
  using ((select auth.jwt()->>'email') = 'admin@koristudio.co.zw');
create policy "kori admin update areas" on public.kori_areas for update to authenticated
  using ((select auth.jwt()->>'email') = 'admin@koristudio.co.zw')
  with check ((select auth.jwt()->>'email') = 'admin@koristudio.co.zw');

insert into public.kori_areas (name, zone, description, seats, bookable, sort_order) values
  ('Monkey Room',       'Indoors',                  'A room of its own',               6,    true,  10),
  ('Mini Monkey Room',  'Indoors',                  'A small room of its own',         6,    true,  20),
  ('Main Area',         'Indoors',                  'In the heart of the café',        null, true,  30), -- probably "Inside Seating", 12
  ('Conference Room',   'Indoors',                  'Private, for meetings and groups', null, false, 40), -- not for booking
  ('Veranda',           'Veranda and front garden', 'Covered, open to the garden',     37,   true,  50),
  ('Front Garden',      'Veranda and front garden', 'Beside the fountain',             27,   true,  60),
  ('Whitehouse Table',  'Veranda and front garden', 'The table at the Whitehouse',     null, true,  70), -- seats to be confirmed
  ('Pavilion',          'Gardens and pavilion',     'The pavilion area',               63,   true,  80),
  ('Kori Wings Garden', 'Gardens and pavilion',     'Garden by the Kori wings',        null, true,  90), -- seats to be confirmed
  ('Tented Area',       'Gardens and pavilion',     'Under canvas on the lawn',        null, true,  100), -- seats to be confirmed
  ('Playground Side',   'Gardens and pavilion',     'Next to the playground',          null, true,  110), -- probably "Play Area", 60
  -- Off until we know they are not another name for an area above
  ('Green Carpet',      'Gardens and pavilion',     '',                                36,   false, 120),
  ('Back Garden',       'Gardens and pavilion',     '',                                26,   false, 130);

-- Most seats in use at any moment of a 90-minute visit starting at p_time
create function public.kori_seats_used(p_area text, p_date date, p_time text, p_skip text default null)
returns int language sql stable security definer set search_path = '' as $$
  select coalesce(max(t.used), 0)::int from (
    select sum(b.guests) as used
    from unnest(array[0, 30, 60]) as step
    join public.kori_bookings b
      on b.area = p_area and b.booking_date = p_date
     and b.status in ('new', 'confirmed', 'seated')
     and b.id is distinct from p_skip
     and p_time::time - time '00:00' + step * interval '1 minute' >= b.booking_time::time - time '00:00'
     and p_time::time - time '00:00' + step * interval '1 minute' <  b.booking_time::time - time '00:00' + interval '90 minutes'
    group by step
  ) t
$$;
revoke all on function public.kori_seats_used(text, date, text, text) from public, anon, authenticated;

-- What guests may see: area names and seats left, never who booked
create function public.kori_seating(p_date date default null, p_time text default null)
returns table (name text, zone text, description text, seats int, seats_left int)
language sql stable security definer set search_path = '' as $$
  select a.name, a.zone, a.description, a.seats,
         case when a.seats is not null and p_date is not null and p_time ~ '^([01]\d|2[0-3]):(00|30)$'
              then greatest(a.seats - public.kori_seats_used(a.name, p_date, p_time), 0) end
  from public.kori_areas a where a.bookable order by a.sort_order
$$;
revoke all on function public.kori_seating(date, text) from public;
grant execute on function public.kori_seating(date, text) to anon, authenticated;

-- Final check at the moment of booking, so two people cannot take the same last seats
create function public.kori_check_seats() returns trigger
language plpgsql security definer set search_path = '' as $$
declare a public.kori_areas; seats_left int;
begin
  if new.area = 'No preference' then return new; end if;
  -- The lock makes simultaneous requests for one area queue up
  select * into a from public.kori_areas where name = new.area for update;
  if not found or not a.bookable then raise exception 'KORI_AREA_CLOSED'; end if;
  if a.seats is null then return new; end if;
  -- Badly formed times are left to the table's own check
  if new.booking_time !~ '^([01]\d|2[0-3]):(00|30)$' then return new; end if;
  seats_left := a.seats - public.kori_seats_used(new.area, new.booking_date, new.booking_time, new.id);
  if new.guests > seats_left then raise exception 'KORI_FULL'; end if;
  return new;
end $$;
revoke all on function public.kori_check_seats() from public, anon, authenticated;
create trigger kori_bookings_check_seats before insert on public.kori_bookings
  for each row execute function public.kori_check_seats();

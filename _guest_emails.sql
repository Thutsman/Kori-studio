-- Remembers which answer (confirmed or cancelled) a guest was last emailed, so each is sent once.
-- Guests cannot set it: the column is not in their insert grant.
alter table public.kori_bookings add column guest_emailed text
  check (guest_emailed in ('confirmed', 'cancelled'));

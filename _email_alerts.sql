-- Calls the kori-alert Edge Function when a booking or takeaway order is saved.
create extension if not exists pg_net;

alter table public.kori_bookings add column alerted_at timestamptz;
alter table public.kori_orders   add column alerted_at timestamptz;

create function public.kori_send_alert() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  -- Queued and sent in the background, so guests never wait for the email
  perform net.http_post(
    url := 'https://xourjibposchcfnsttuv.supabase.co/functions/v1/kori-alert',
    body := jsonb_build_object('table', tg_table_name, 'id', new.id),
    -- The project's public anon key (not a secret). Update it here if the legacy keys are ever disabled.
    headers := jsonb_build_object('Content-Type', 'application/json', 'Authorization', 'Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InhvdXJqaWJwb3NjaGNmbnN0dHV2Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjQ5MzIzMjAsImV4cCI6MjA4MDUwODMyMH0.AEgniXtv4tr0NYb_nv0hgamOXZgB_Pvg2oowjJKhU-0'),
    timeout_milliseconds := 20000
  );
  return new;
exception when others then
  -- An alert problem must never stop a booking or order from saving
  raise warning 'kori alert not queued: %', sqlerrm;
  return new;
end $$;
revoke execute on function public.kori_send_alert() from public, anon, authenticated;

create trigger kori_booking_alert after insert on public.kori_bookings
  for each row execute function public.kori_send_alert();
create trigger kori_order_alert after insert on public.kori_orders
  for each row execute function public.kori_send_alert();

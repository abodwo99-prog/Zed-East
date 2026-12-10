-- Zed East — إشعارات Push: Trigger بدل الـ Webhook (شغّله مرة واحدة في SQL Editor)
create extension if not exists pg_net;

create or replace function public.push_on_notification() returns trigger
language plpgsql security definer set search_path = public, extensions as $f$
begin
  begin
    perform net.http_post(
      url := 'https://vtuhfzntevjuhhbhqdhu.supabase.co/functions/v1/send-push',
      headers := jsonb_build_object('Content-Type','application/json','Authorization','Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InZ0dWhmem50ZXZqdWhoYmhxZGh1Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTY3MzQ5MjksImV4cCI6MjExMjMxMDkyOX0.XlbpG8zLyDRAjOg6BtlP00s6zM9VLQuEoW3pMm3FUSY'),
      body := jsonb_build_object('type','INSERT','table','notifications','schema','public','record',to_jsonb(new)),
      timeout_milliseconds := 5000);
  exception when others then
    null; -- الإشعار ما يفشلش لو الـ push وقع
  end;
  return new;
end $f$;

drop trigger if exists trg_push_on_notification on public.notifications;
create trigger trg_push_on_notification after insert on public.notifications
  for each row execute function public.push_on_notification();

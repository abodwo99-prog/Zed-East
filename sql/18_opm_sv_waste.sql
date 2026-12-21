-- ============================================================
-- ZED East (Residential) — مشرف OPM يأكّد رفع المخلفات من أيقونة البند داخل شاشة رفع المخلفات، في يوم الرفع فقط
-- (التعليم النهارده بس؛ ومينفعش يعدّل أو يلغي علامة من يوم تاني). آمن للتكرار.
-- ============================================================
drop policy if exists svci_update_opm_sv on public.svc_items;
create policy svci_update_opm_sv on public.svc_items as permissive for update to authenticated
  using (my_role() = 'opm_sv' and service = 'waste') with check (my_role() = 'opm_sv' and service = 'waste');

create or replace function public.guard_svc_items() returns trigger
language plpgsql security definer set search_path to 'public' as $$
declare r text := public.my_role();
        keep text[] := array['done','done_at','done_by','done_by_name','done_shift'];
        today date := (now() at time zone 'Africa/Cairo')::date;
begin
  if auth.uid() is null or r in ('admin','opm') then return coalesce(new, old); end if;
  if tg_op in ('INSERT','DELETE') then raise exception 'إدارة القوائم للإدارة و OPM بس'; end if;
  if r = 'opm_sv' then
    if new.service is distinct from 'waste' then raise exception 'القائمة دي مش تبع دورك'; end if;
    if (to_jsonb(new) - keep) is distinct from (to_jsonb(old) - keep) then raise exception 'مسموح لدورك بالتعليم على البند بس'; end if;
    -- يوم الرفع فقط: لو البند متعلّم من يوم تاني مينفعش يتغيّر، والتعليم الجديد لازم يبقى بتاريخ النهارده
    if old.done is true and old.done_at is not null and (old.done_at at time zone 'Africa/Cairo')::date <> today then
      raise exception 'مينفعش تعدّل رفع مخلفات من يوم تاني';
    end if;
    if new.done is true and old.done is not true and (new.done_at is null or (new.done_at at time zone 'Africa/Cairo')::date <> today) then
      raise exception 'التعليم لازم يبقى بتاريخ النهارده';
    end if;
    return new;
  end if;
  if r is distinct from public.svc_role(new.service) then raise exception 'القائمة دي مش تبع دورك'; end if;
  if (to_jsonb(new) - keep) is distinct from (to_jsonb(old) - keep) then raise exception 'مسموح لدورك بالتعليم على البند بس'; end if;
  return new;
end $$;

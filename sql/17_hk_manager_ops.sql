-- ============================================================
-- ZED East (Residential) — مدير HK: حضور المشرفين + الحضور اليومي، والمشرف يمسك أكتر من زون
-- آمن للتكرار.
-- ============================================================

-- 1) المشرف يمسك أكتر من زون: نسمح بأكتر من صف للمشرف في نفس اليوم والوردية (صف لكل زون)
drop index if exists public.hk_supervisor_assignments_date_shift_supervisor_id_key;
do $$
declare c text;
begin
  select conname into c from pg_constraint
   where conrelid = 'public.hk_supervisor_assignments'::regclass and contype = 'u'
     and pg_get_constraintdef(oid) like '%date, shift, supervisor_id%';
  if c is not null then execute format('alter table public.hk_supervisor_assignments drop constraint %I', c); end if;
end $$;
create unique index if not exists hk_supervisor_assignments_unique_zone
  on public.hk_supervisor_assignments (date, shift, supervisor_id, coalesce(zone_id, 'units'));

-- 2) مدير HK يسجّل حضور المشرفين (daily_presence)
drop policy if exists dist_write_presence_mgr on public.daily_presence;
create policy dist_write_presence_mgr on public.daily_presence as permissive for all to authenticated
  using (my_role() = 'hk_manager') with check (my_role() = 'hk_manager');

-- 3) مدير HK يضيف الحضور اليومي (attendance_records): نشيل منع مدير الموقع + نسمح له بالإضافة
create or replace function public.guard_attendance_insert() returns trigger
language plpgsql security definer set search_path to 'public' as $$
begin
  return new;
end $$;
drop policy if exists insert_attendance_hk_manager on public.attendance_records;
create policy insert_attendance_hk_manager on public.attendance_records as permissive for insert to authenticated
  with check (my_role() = 'hk_manager');

-- 4) إشعار مشرف OPM لتأكيد الحضور يشمل اللي بيسجّله مدير HK
create or replace function public.tg_opm_sv_attendance() returns trigger
language plpgsql security definer set search_path to 'public' as $$
begin
  if (select role from public.profiles where id = new.entered_by) in ('hk_admin','hk_manager') then
    perform public.zw_notify_role(array['opm_sv'], 'حضور اليوم محتاج تأكيدك', 'تم تسجيل أعداد الحضور — اتأكد إنها صح عشان تنزل فعليًا', 'home', 'opm_review', new.id::text);
  end if;
  return new;
end $$;

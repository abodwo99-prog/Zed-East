-- ============================================================
-- ZED East — النادي (ZEC) فقط: شغّله على مشروع Supabase بتاع النادي (مش السكني)
-- 1) إداري HK يبدأ التوزيع + يوزّع المشرفين على الزونات (زي مدير HK)
-- 2) المشرف يمسك أكتر من زون (صف لكل زون)
-- 3) المشرف الأول المسائي يسجّل عدد العمال اللي معاه زي المشرف
-- آمن للتكرار.
-- ============================================================
drop policy if exists dist_write_sessions_hk_admin on public.distribution_sessions;
create policy dist_write_sessions_hk_admin on public.distribution_sessions as permissive for all to authenticated
  using (my_role() = 'hk_admin') with check (my_role() = 'hk_admin');

drop policy if exists hk_zone_assignments_write_hk_admin on public.hk_zone_assignments;
create policy hk_zone_assignments_write_hk_admin on public.hk_zone_assignments as permissive for all to authenticated
  using (my_role() = 'hk_admin') with check (my_role() = 'hk_admin');

drop policy if exists hk_supervisor_assignments_write_hk_admin on public.hk_supervisor_assignments;
create policy hk_supervisor_assignments_write_hk_admin on public.hk_supervisor_assignments as permissive for all to authenticated
  using (my_role() = 'hk_admin') with check (my_role() = 'hk_admin');

-- المشرف على أكتر من زون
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

-- عدد العمال: المشرف الأول (مسائي) يسجّل عماله
drop policy if exists wc_insert on public.hk_worker_counts;
create policy wc_insert on public.hk_worker_counts as permissive for insert to authenticated
  with check (supervisor_id = auth.uid() and my_role() in ('supervisor','hk_senior_supervisor'));

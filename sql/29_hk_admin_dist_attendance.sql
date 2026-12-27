-- ============================================================
-- ZED East — شغّله على المشروعين: السكني + النادي
-- إداري HK (hk_admin): الحضور اليومي + توزيع العمالة (بدء التوزيع + توزيع المشرفين على الزونات)
-- آمن للتكرار (ممكن يتشغل على النادي حتى لو sql/zec/20 اتشغل قبل كده).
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

-- الحضور اليومي (الحاضرين) + تسجيل حضور الإداري
drop policy if exists dist_write_presence_hk_admin on public.daily_presence;
create policy dist_write_presence_hk_admin on public.daily_presence as permissive for all to authenticated
  using (my_role() = 'hk_admin') with check (my_role() = 'hk_admin');

drop policy if exists insert_attendance_hk_admin on public.attendance_records;
create policy insert_attendance_hk_admin on public.attendance_records as permissive for insert to authenticated
  with check (my_role() = 'hk_admin');

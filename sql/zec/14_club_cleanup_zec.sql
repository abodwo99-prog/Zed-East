-- ============================================================
-- ZED East — شغّله على النادي (ZEC) فقط (آمن للتكرار)
-- 1) مدير HK يسجّل الحضور اليومي ويحضّر المشرفين في النادي
-- 2) النادي مفيهوش وحدات: نشيل أي توزيع "مشرف وحدات" قديم
-- 3) القوائم المجدولة في النادي: من غير اعتماد مشرف أول — مفيش إشعار "جاهزة للاعتماد"
-- ============================================================

-- 1) حضور المشرفين + الحضور اليومي لمدير HK
drop policy if exists dist_write_presence_mgr on public.daily_presence;
create policy dist_write_presence_mgr on public.daily_presence as permissive for all to authenticated
  using (my_role() = 'hk_manager') with check (my_role() = 'hk_manager');

create or replace function public.guard_attendance_insert() returns trigger
language plpgsql security definer set search_path to 'public' as $$
begin
  return new;
end $$;
drop policy if exists insert_attendance_hk_manager on public.attendance_records;
create policy insert_attendance_hk_manager on public.attendance_records as permissive for insert to authenticated
  with check (my_role() = 'hk_manager');

-- 2) مفيش مشرفين وحدات في النادي
delete from public.hk_supervisor_assignments where kind = 'units';

-- 3) إشعار "قائمة جاهزة للاعتماد" للسنيور مش مطلوب في النادي (القائمة بتتقفل أول ما المشرف يخلّصها)
create or replace function public.trg_notify_task_run()
 returns trigger
 language plpgsql
 security definer
 set search_path to 'public'
as $function$
declare lname text; zid text; seniors uuid[];
begin
  begin
    select name into lname from public.task_lists where id = new.list_id;
    if coalesce(new.supervisor_marked_done,false) and not coalesce(old.supervisor_marked_done,false)
       and new.status is distinct from 'completed' then
      select zone_id into zid from public.hk_zone_tasks where list_id = new.list_id;
      if zid is not null then
        select array_agg(senior_id) into seniors from public.hk_zone_assignments where date = new.date and zone_id = zid;
      end if;
      if seniors is null or cardinality(seniors) = 0 then
        seniors := public.present_uids(new.date, null, array['hk_senior_supervisor']);
      end if;
      perform public.notify_users(seniors, 'قائمة جاهزة للاعتماد', coalesce(lname,''), 'distribution', 'task_ready', new.id);
    end if;
    if coalesce(new.rework_count,0) > coalesce(old.rework_count,0) then
      perform public.notify_users(array[new.marked_by, new.assigned_to], 'القائمة اترجعت لإعادة الفحص ⚠️',
        coalesce(lname,'') || coalesce(' — ' || new.review_note, ''), 'today', 'task_rework', new.id);
    end if;
    if new.assigned_to is not null and new.assigned_to is distinct from old.assigned_to then
      perform public.notify_users(array[new.assigned_to], 'مهمة اتحددت لك', coalesce(lname,''), 'today', 'task_assigned', new.id);
    end if;
  exception when others then raise warning 'notify task_run: %', sqlerrm; end;
  return new;
end $function$;

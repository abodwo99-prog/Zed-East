-- ============================================================
-- ZED East — النادي (ZEC) فقط: شغّله على مشروع Supabase بتاع النادي (مش السكني)
-- إشعار "قائمة جاهزة للاعتماد" يوصل لإداري HK (هو اللي بيعتمد مهمات اليوم زي المشرف الأول).
-- آمن للتكرار.
-- ============================================================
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
      -- النادي: الاعتماد عند إداري HK (زي المشرف الأول)
      seniors := public.uids_by_role(array['hk_admin']);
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

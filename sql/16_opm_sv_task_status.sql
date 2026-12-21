-- ============================================================
-- ZED East (Residential) — مشرف OPM يعدّل حالة المهام المجدولة (بسبب إلزامي) + إشعار لمدير الموقع والإدارة
-- آمن للتكرار.
-- ============================================================
create or replace function public.opm_sv_set_task_status(p_run_id text, p_status text, p_note text)
returns jsonb
language plpgsql security definer set search_path to 'public' as $$
declare
  v_uid uuid := auth.uid(); v_role text; v_name text; v_run record; v_list record; v_label text;
begin
  select role, full_name into v_role, v_name from public.profiles where id = v_uid and active is not false;
  if v_role is null or v_role not in ('opm_sv','admin','opm') then raise exception 'not allowed'; end if;
  if p_status not in ('completed','incomplete') then raise exception 'bad status'; end if;
  if coalesce(btrim(p_note),'') = '' then raise exception 'reason required'; end if;
  select * into v_run from public.task_runs where id = p_run_id;
  if not found then raise exception 'task not found'; end if;
  select * into v_list from public.task_lists where id = v_run.list_id;

  if p_status = 'completed' then
    update public.task_runs
       set status = 'completed', supervisor_marked_done = true,
           supervisor_marked_done_at = coalesce(supervisor_marked_done_at, now()),
           completed_at = now(), review_status = 'approved', reviewed_by = v_uid,
           review_note = 'مشرف OPM: ' || btrim(p_note)
     where id = p_run_id;
    v_label := 'اتعتمدت كمكتملة';
  else
    update public.task_runs
       set status = 'incomplete', supervisor_marked_done = false, supervisor_marked_done_at = null,
           completed_at = null, review_status = 'rejected', reviewed_by = v_uid,
           review_note = 'مشرف OPM: ' || btrim(p_note)
     where id = p_run_id;
    v_label := 'اترجعت غير مكتملة';
  end if;

  perform public.zw_notify_role(array['hk_manager','admin','opm'],
    'مشرف OPM عدّل حالة مهمة',
    coalesce(v_list.name,'') || ' (' || v_run.date || ') — ' || v_label || ' — ' || btrim(p_note) || ' — ' || coalesce(v_name,''),
    'tasks', 'opm_task_status', p_run_id);
  return jsonb_build_object('status', p_status);
end $$;
grant execute on function public.opm_sv_set_task_status(text, text, text) to authenticated;

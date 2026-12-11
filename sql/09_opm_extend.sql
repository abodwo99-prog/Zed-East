-- =====================================================================
-- Zed East / ZEC — تمديد 15 دقيقة بعد رفض مشرف OPM + عدّاد 30 دقيقة + بنود يومية جديدة
-- ملف واحد، آمن تشغّله أكتر من مرة. شغّله في SQL Editor على المشروع (Residential و/أو ZEC).
-- =====================================================================

-- ---------------------------------------------------------------- 1) تمديد 15 دقيقة
alter table public.task_runs add column if not exists extend_until timestamptz;

create or replace function public.tg_task_run_extend() returns trigger language plpgsql security definer set search_path to 'public' as $f$
begin
  -- كل رفض جديد (rework_count بيزيد) في نفس اليوم بيضيف 15 دقيقة فوق أكبر قيمة من (الآن، التمديد الحالي)
  if coalesce(new.rework_count,0) > coalesce(old.rework_count,0)
     and new.date = (now() at time zone 'Africa/Cairo')::date then
    new.extend_until := greatest(now(), coalesce(old.extend_until, now())) + interval '15 minutes';
  end if;
  return new;
end $f$;
drop trigger if exists trg_task_run_extend on public.task_runs;
create trigger trg_task_run_extend before update of rework_count on public.task_runs for each row execute function public.tg_task_run_extend();

-- guard: التمديد الشغّال مايتقفلش على المشرف
CREATE OR REPLACE FUNCTION public.guard_closed_task_run()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  l record; r text;
  cairo_now timestamp := (now() at time zone 'Africa/Cairo');
  is_closed boolean := false;
begin
  if auth.uid() is null then return new; end if;                       -- cron / service role
  if coalesce(old.supervisor_marked_done,false) then return new; end if; -- اتأكدت قبل القفل
  if not ( (new.status = 'completed' and old.status is distinct from 'completed')
        or (coalesce(new.supervisor_marked_done,false) and not coalesce(old.supervisor_marked_done,false))
        or (new.review_status = 'rejected' and old.review_status is distinct from 'rejected') ) then
    return new;
  end if;
  select role into r from public.profiles where id = auth.uid();
  if r in ('admin','opm','opm_sv') then return new; end if;   -- opm_sv: قراره بيعدّي من opm_sv_decide (والـ RLS بيمنعه من تعديل مباشر)
  -- تمديد 15 دقيقة بعد رفض مشرف OPM: لسه ما خلصش وتاريخ المهمة النهارده → القفل مايمنعش
  if old.extend_until is not null and old.extend_until > now() and new.date = cairo_now::date then return new; end if;
  select * into l from public.task_lists where id = new.list_id;
  if l.id is null or coalesce(l.close_time,'') = '' then return new; end if;
  is_closed := new.date < cairo_now::date
    or ( new.date = cairo_now::date and cairo_now::time >= l.close_time::time
         and (coalesce(l.open_time,'') = '' or l.open_time::time <= l.close_time::time) );
  if is_closed then
    raise exception 'المهمة اتقفلت بعد الوقت — الأدمن / OPM بس اللي يقدر يعتمدها';
  end if;
  return new;
end $function$
;

-- إشعار 'المهمة اتقفلت' يتجاهل المهام اللي تمديدها شغال
CREATE OR REPLACE FUNCTION public.notify_missed_tasks()
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare cairo_now timestamp := (now() at time zone 'Africa/Cairo');
begin
  insert into public.notifications (user_id, title, body, tab, kind, ref_id)
  select p.id,
         '⛔ مهمة اتقفلت قبل التنفيذ',
         l.name || ' — اتقفلت الساعة ' || l.close_time || ' ومتنفذتش',
         'tasks', 'task_missed', r.id
  from public.task_runs r
  join public.task_lists l on l.id = r.list_id
  cross join public.profiles p
  where p.role in ('admin','opm') and coalesce(p.active, true)
    and r.status <> 'completed' and r.supervisor_marked_done = false
    and not (r.extend_until is not null and r.extend_until > now())
    and coalesce(l.close_time,'') <> ''
    and r.date >= cairo_now::date - 1
    and ( r.date < cairo_now::date
          or ( r.date = cairo_now::date
               and cairo_now::time >= l.close_time::time
               and (coalesce(l.open_time,'') = '' or l.open_time::time <= l.close_time::time) ) )
  on conflict (user_id, ref_id) where kind = 'task_missed' do nothing;
end $function$
;

-- ---------------------------------------------------------------- 4) opm_due: عدّاد 30 دقيقة لكل بند
create table if not exists public.opm_due (
  kind text not null,
  ref_id text not null,
  title text,
  body text,
  due_at timestamptz not null,
  alerted boolean not null default false,
  created_at timestamptz not null default now(),
  primary key (kind, ref_id)
);
alter table public.opm_due enable row level security;
drop policy if exists opm_due_select on public.opm_due;
create policy opm_due_select on public.opm_due as permissive for select to authenticated using (zw_role() in ('admin','opm','opm_sv'));
-- الكتابة من دوال security definer بس (مفيش policy كتابة)
revoke all on public.opm_due from anon, authenticated;
grant select on public.opm_due to authenticated;
grant all on public.opm_due to service_role;

create or replace function public.opm_due_touch(p_kind text, p_ref text, p_title text, p_body text) returns void
language plpgsql security definer set search_path to 'public' as $f$
begin
  insert into public.opm_due (kind, ref_id, title, body, due_at, alerted)
  values (p_kind, p_ref, p_title, p_body, now() + interval '30 minutes', false)
  on conflict (kind, ref_id) do update set title = excluded.title, body = excluded.body, due_at = excluded.due_at, alerted = false;
end $f$;
revoke all on function public.opm_due_touch(text,text,text,text) from public, anon, authenticated;
grant execute on function public.opm_due_touch(text,text,text,text) to service_role;

-- ---------------------------------------------------------------- 2/4) الـ triggers القديمة + upsert للعدّاد
CREATE OR REPLACE FUNCTION public.tg_opm_sv_attendance()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if (select role from public.profiles where id = new.entered_by) = 'hk_admin' then
    perform public.zw_notify_role(array['opm_sv'], 'حضور اليوم محتاج تأكيدك', 'إداري HK سجّل أعداد الحضور — اتأكد إنها صح عشان تنزل فعليًا', 'home', 'opm_review', new.id::text);
    perform public.opm_due_touch('attendance', new.id::text, 'حضور — ' || coalesce(new.phase,''), 'أعداد الحضور ' || new.date);
  end if;
  return new;
end $function$
;

CREATE OR REPLACE FUNCTION public.tg_opm_sv_facade_done()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if new.status = 'completed' and old.status is distinct from 'completed' then
    perform public.zw_notify_role(array['opm_sv'], 'أعمال واجهات خلصت — مستنية اعتمادك', coalesce(new.description,''), 'home', 'opm_review', new.id::text);
    perform public.opm_due_touch('facade_work', new.id::text, 'واجهات — ' || coalesce(new.description,''), 'أعمال واجهات ' || new.date);
  end if;
  return new;
end $function$
;

CREATE OR REPLACE FUNCTION public.tg_opm_sv_facade_order_done()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if new.order_type = 'facade_cleaning' and new.status = 'completed' and old.status is distinct from 'completed' then
    perform public.zw_notify_role(array['opm_sv'], 'أوردر واجهات خلص — مستني اعتمادك', coalesce(new.unit_code,''), 'home', 'opm_review', new.id::text);
    perform public.opm_due_touch('facade_order', new.id::text, 'واجهات (أوردر) — ' || coalesce(new.unit_code,''), 'أوردر واجهات ' || new.scheduled_date);
  end if;
  return new;
end $function$
;

CREATE OR REPLACE FUNCTION public.tg_opm_sv_pest_done()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if new.status = 'completed' and old.status is distinct from 'completed' then
    perform public.zw_notify_role(array['opm_sv'], 'مكافحة حشرات خلصت — مستنية اعتمادك', coalesce(new.unit_code,''), 'home', 'opm_review', new.id::text);
    perform public.opm_due_touch('pest', new.id::text, 'مكافحة — ' || coalesce(new.unit_code,''), 'مكافحة ' || new.scheduled_date);
  end if;
  return new;
end $function$
;

CREATE OR REPLACE FUNCTION public.tg_opm_sv_task_done()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v_name text;
begin
  if new.status = 'completed' and old.status is distinct from 'completed' then
    select name into v_name from public.task_lists where id = new.list_id;
    perform public.zw_notify_role(array['opm_sv'], 'مهمة مجدولة اتعتمدت — مستنية قرارك', coalesce(v_name,''), 'home', 'opm_review', new.id::text);
    perform public.opm_due_touch('task', new.id::text, 'مهمة — ' || coalesce(v_name,''), 'مهمة مجدولة ' || new.date);
  end if;
  return new;
end $function$
;

-- ---------------------------------------------------------------- 2/3) قرار مشرف OPM (رفض +15 دقيقة، أنواع جديدة، قفل بعد العدّاد)
CREATE OR REPLACE FUNCTION public.opm_sv_decide(p_kind text, p_ref text, p_decision text, p_note text DEFAULT NULL::text, p_photos jsonb DEFAULT NULL::jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_notify uuid[]; v_a text; v_b text;
  v_uid uuid := auth.uid(); v_role text; v_name text;
  v_status text; v_date date; v_title text; v_return_to uuid;
  v_run record; v_list record; v_close time; v_open boolean := false;
  v_cairo timestamp := now() at time zone 'Africa/Cairo';
  v_id text := 'opr_' || substr(md5(random()::text || clock_timestamp()::text), 1, 12);
begin
  select role, full_name into v_role, v_name from public.profiles where id = v_uid and active is not false;
  if v_role is null or v_role not in ('opm_sv','admin','opm') then raise exception 'not allowed'; end if;
  if p_decision not in ('approve','reject') then raise exception 'bad decision'; end if;
  if p_decision = 'reject' and coalesce(btrim(p_note),'') = '' then raise exception 'reason required'; end if;
  -- عدّاد 30 دقيقة: مشرف OPM مايقدرش يقرر بعد ما الوقت يخلص (الأدمن / OPM يقدروا دايمًا)
  if v_role = 'opm_sv' and exists (select 1 from public.opm_due where kind = p_kind and ref_id = p_ref and due_at < now()) then
    raise exception 'الوقت خلص — القرار بقى للأدمن / OPM';
  end if;

  if p_kind = 'task' then
    select * into v_run from public.task_runs where id = p_ref; if not found then raise exception 'task not found'; end if;
    select * into v_list from public.task_lists where id = v_run.list_id;
    v_date := v_run.date; v_title := v_list.name; v_return_to := coalesce(v_run.verified_by, v_run.reviewed_by);
    if p_decision = 'approve' then v_status := 'approved';
    else
      -- رفض مهمة النهارده بيرجّعها دايمًا (حتى لو وقتها خلص) ويفتحها +15 دقيقة (trigger tg_task_run_extend). الأيام اللي فاتت بتتقفل مرفوضة نهائي.
      v_open := (v_run.date = v_cairo::date);
      if v_open then
        v_status := 'returned';
        delete from public.task_run_items where run_id = p_ref;
        update public.task_runs set status = 'incomplete', supervisor_marked_done = false, supervisor_marked_done_at = null,
               review_status = 'rejected', review_note = 'مشرف OPM: ' || p_note, reviewed_by = v_uid,
               rework_count = coalesce(rework_count,0) + 1, completed_at = null where id = p_ref;
        v_notify := array[v_run.assigned_to, v_run.marked_by, v_return_to];
        insert into public.notifications (user_id, title, body, tab, kind, ref_id)
        select distinct u, 'مشرف OPM رفض مهمة — معاك 15 دقيقة زيادة لحل المشكلة', v_title || ' — ' || p_note, 'distribution', 'opm_return', p_ref
        from unnest(v_notify) as u where u is not null;
      else
        v_status := 'rejected';   -- window is over: closed as rejected, counted in the KPI
        perform public.zw_notify_role(array['admin','opm'], 'مهمة اتقفلت مرفوضة من مشرف OPM', v_title || ' (' || v_date || ') — ' || p_note, 'home', 'opm_rejected', p_ref);
      end if;
    end if;
  elsif p_kind = 'pest' then
    select scheduled_date, unit_code, assigned_supervisor_id into v_date, v_title, v_return_to from public.pest_control_requests where id = p_ref;
    if not found then raise exception 'request not found'; end if;
    v_title := 'مكافحة — ' || coalesce(v_title,'');
    if p_decision = 'approve' then v_status := 'approved'; else
      v_status := 'returned';
      update public.pest_control_requests set status = 'in_progress', notes = coalesce(notes,'') || E'\nمشرف OPM: ' || p_note where id = p_ref;
      if v_return_to is not null then insert into public.notifications (user_id, title, body, tab, kind, ref_id)
        values (v_return_to, 'مشرف OPM رجّع أعمال مكافحة', v_title || ' — ' || p_note, 'pest', 'opm_return', p_ref); end if;
    end if;
  elsif p_kind = 'facade_work' then
    select date, description, completed_by into v_date, v_title, v_return_to from public.facade_works where id = p_ref;
    if not found then raise exception 'work not found'; end if;
    v_title := 'واجهات — ' || coalesce(v_title,'');
    if p_decision = 'approve' then v_status := 'approved'; else
      v_status := 'returned';
      update public.facade_works set status = 'scheduled', completed_at = null where id = p_ref;
      if v_return_to is not null then insert into public.notifications (user_id, title, body, tab, kind, ref_id)
        values (v_return_to, 'مشرف OPM رجّع أعمال واجهات', v_title || ' — ' || p_note, 'facade', 'opm_return', p_ref); end if;
    end if;
  elsif p_kind = 'facade_order' then
    select scheduled_date, unit_code, assigned_supervisor_id into v_date, v_title, v_return_to from public.paid_service_orders where id = p_ref;
    if not found then raise exception 'order not found'; end if;
    v_title := 'واجهات (أوردر) — ' || coalesce(v_title,'');
    if p_decision = 'approve' then v_status := 'approved'; else
      v_status := 'returned';
      update public.paid_service_orders set status = 'in_progress' where id = p_ref;
      if v_return_to is not null then insert into public.notifications (user_id, title, body, tab, kind, ref_id)
        values (v_return_to, 'مشرف OPM رجّع أوردر واجهات', v_title || ' — ' || p_note, 'facade', 'opm_return', p_ref); end if;
    end if;
  elsif p_kind = 'attendance' then
    select date, coalesce(phase,'') , entered_by into v_date, v_title, v_return_to from public.attendance_records where id::text = p_ref;
    if not found then raise exception 'attendance record not found'; end if;
    v_title := 'حضور — ' || v_title;
    if p_decision = 'approve' then v_status := 'approved'; else
      v_status := 'returned';
      if v_return_to is not null then insert into public.notifications (user_id, title, body, tab, kind, ref_id)
        values (v_return_to, 'مشرف OPM: أعداد الحضور محتاجة مراجعة', v_title || ' — ' || p_note, 'attendance', 'opm_return', p_ref); end if;
    end if;
  elsif p_kind = 'pest_sched' then
    v_a := split_part(p_ref,'@',1); v_b := split_part(p_ref,'@',2);
    select d.date, 'مكافحة (جدول) — ' || coalesce(r.task,''), d.done_by into v_date, v_title, v_return_to
      from public.pest_schedule_done d left join public.pest_schedule_rows r on r.id = d.row_id
     where d.row_id = v_a and d.date = v_b::date;
    if not found then raise exception 'item not found'; end if;
    if p_decision = 'approve' then v_status := 'approved'; else
      v_status := 'returned';
      delete from public.pest_schedule_done where row_id = v_a and date = v_b::date;
      if v_return_to is not null then insert into public.notifications (user_id, title, body, tab, kind, ref_id)
        values (v_return_to, 'مشرف OPM رجّع بند مكافحة', v_title || ' — ' || p_note, 'pest', 'opm_return', p_ref); end if;
    end if;
  elsif p_kind = 'svc_item' then
    v_a := split_part(p_ref,'@',1); v_b := split_part(p_ref,'@',2);
    select v_b::date, coalesce(l.name,'') || ' — ' || i.label, i.done_by into v_date, v_title, v_return_to
      from public.svc_items i left join public.svc_lists l on l.id = i.list_id where i.id = v_a;
    if not found then raise exception 'item not found'; end if;
    if p_decision = 'approve' then v_status := 'approved'; else
      v_status := 'returned';
      -- نفس الـ setting بتاع الـ reset اليومي: مايسجّلش لوج، ومسح لوج البند اللي اتعلّم النهارده بإيدينا
      perform set_config('app.skip_svc_log', '1', true);
      perform set_config('zw.opm_decide', '1', true);
      update public.svc_items set done = false, done_at = null, done_by = null, done_by_name = null, done_shift = null where id = v_a;
      delete from public.svc_item_log where item_id = v_a and log_date = v_b::date;
      if v_return_to is not null then insert into public.notifications (user_id, title, body, tab, kind, ref_id)
        values (v_return_to, 'مشرف OPM رجّع بند', v_title || ' — ' || p_note, 'facade', 'opm_return', p_ref); end if;
    end if;
  elsif p_kind = 'waste' then
    select date, description, assigned_supervisor_id into v_date, v_title, v_return_to from public.waste_removal_jobs where id = p_ref;
    if not found then raise exception 'job not found'; end if;
    v_title := 'رفع مخلفات — ' || coalesce(v_title,'');
    if p_decision = 'approve' then v_status := 'approved'; else
      v_status := 'returned';
      update public.waste_removal_jobs set status = 'scheduled', reason = null, updated_at = now() where id = p_ref;
      if v_return_to is not null then insert into public.notifications (user_id, title, body, tab, kind, ref_id)
        values (v_return_to, 'مشرف OPM رجّع مهمة مخلفات', v_title || ' — ' || p_note, 'waste', 'opm_return', p_ref); end if;
    end if;
  else
    raise exception 'unknown kind';
  end if;

  insert into public.opm_reviews (id, kind, ref_id, date, status, note, photos, decided_by, decided_by_name)
  values (v_id, p_kind, p_ref, v_date, v_status, nullif(btrim(coalesce(p_note,'')),''), p_photos, v_uid, v_name);
  delete from public.opm_due where kind = p_kind and ref_id = p_ref;   -- القرار اتاخد: يتمسح العدّاد
  return jsonb_build_object('status', v_status);
end $function$
;

-- guard بنود svc: يسمح بتراجع مشرف OPM من جوه opm_sv_decide
CREATE OR REPLACE FUNCTION public.guard_svc_items()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare r text := public.my_role();
        keep text[] := array['done','done_at','done_by','done_by_name','done_shift'];
begin
  if auth.uid() is null or r in ('admin','opm') or current_setting('zw.opm_decide', true) = '1' then return coalesce(new, old); end if;   -- zw.opm_decide: بيتظبط جوه opm_sv_decide بس
  if tg_op in ('INSERT','DELETE') then raise exception 'إدارة القوائم للإدارة و OPM بس'; end if;
  if r is distinct from public.svc_role(new.service) then raise exception 'القائمة دي مش تبع دورك'; end if;
  if (to_jsonb(new) - keep) is distinct from (to_jsonb(old) - keep) then raise exception 'مسموح لدورك بالتعليم على البند بس'; end if;
  return new;
end $function$
;

-- ---------------------------------------------------------------- 3) بنود يومية جديدة محتاجة تأكيد مشرف OPM
create or replace function public.tg_opm_sv_pest_sched() returns trigger language plpgsql security definer set search_path to 'public' as $f$
declare v_task text;
begin
  select task into v_task from public.pest_schedule_rows where id = new.row_id;
  perform public.zw_notify_role(array['opm_sv'], 'بند مكافحة اتنفّذ — مستني تأكيدك', coalesce(v_task,''), 'home', 'opm_review', new.row_id || '@' || new.date);
  perform public.opm_due_touch('pest_sched', new.row_id || '@' || new.date, 'مكافحة (جدول) — ' || coalesce(v_task,''), 'بند مكافحة ' || new.date);
  return new;
end $f$;
drop trigger if exists trg_opm_sv_pest_sched on public.pest_schedule_done;
create trigger trg_opm_sv_pest_sched after insert on public.pest_schedule_done for each row execute function public.tg_opm_sv_pest_sched();

create or replace function public.tg_opm_sv_svc_item() returns trigger language plpgsql security definer set search_path to 'public' as $f$
declare v_list text; v_ref text; v_date date;
begin
  if new.done is true and coalesce(old.done,false) is not true then
    v_date := (coalesce(new.done_at, now()) at time zone 'Africa/Cairo')::date;
    v_ref := new.id || '@' || v_date;
    select name into v_list from public.svc_lists where id = new.list_id;
    perform public.zw_notify_role(array['opm_sv'], 'بند اتنفّذ — مستني تأكيدك', coalesce(v_list,'') || ' — ' || new.label, 'home', 'opm_review', v_ref);
    perform public.opm_due_touch('svc_item', v_ref, coalesce(v_list,'') || ' — ' || new.label, 'بند ' || v_date);
  end if;
  return new;
end $f$;
drop trigger if exists trg_opm_sv_svc_item on public.svc_items;
create trigger trg_opm_sv_svc_item after update of done on public.svc_items for each row execute function public.tg_opm_sv_svc_item();

create or replace function public.tg_opm_sv_waste_job() returns trigger language plpgsql security definer set search_path to 'public' as $f$
begin
  if new.status in ('completed','not_done') and old.status is distinct from new.status then
    perform public.zw_notify_role(array['opm_sv'], 'مهمة رفع مخلفات اتقفلت — مستنية تأكيدك', coalesce(new.description,''), 'home', 'opm_review', new.id);
    perform public.opm_due_touch('waste', new.id, 'رفع مخلفات — ' || coalesce(new.description,''), case when new.status = 'completed' then 'تم' else 'لم يتم' end || ' — ' || new.date);
  end if;
  return new;
end $f$;
drop trigger if exists trg_opm_sv_waste_job on public.waste_removal_jobs;
create trigger trg_opm_sv_waste_job after update of status on public.waste_removal_jobs for each row execute function public.tg_opm_sv_waste_job();

-- ---------------------------------------------------------------- 4) Cron كل دقيقة: إشعار الأدمن / OPM مرة واحدة + تنضيف بعد 3 أيام
create or replace function public.opm_due_alert() returns void language plpgsql security definer set search_path to 'public' as $f$
declare r record;
begin
  for r in update public.opm_due set alerted = true where due_at < now() and not alerted returning kind, ref_id, title, body loop
    perform public.zw_notify_role(array['admin','opm'], 'مشرف OPM ماخدش قرار', coalesce(r.title,'') || coalesce(' — ' || r.body,''), 'home', 'opm_overdue', r.ref_id);
  end loop;
  delete from public.opm_due where due_at < now() - interval '3 days';
end $f$;
revoke all on function public.opm_due_alert() from public, anon, authenticated;
grant execute on function public.opm_due_alert() to service_role;
do $$ begin
  if exists (select 1 from pg_namespace where nspname = 'cron') then
    perform cron.schedule('opm-due-alert', '* * * * *', 'select public.opm_due_alert()');
  end if;
end $$;

-- إعادة تأكيد صلاحيات تنفيذ الدالة المعدّلة
revoke all on function public.opm_sv_decide(text,text,text,text,jsonb) from public, anon;
grant execute on function public.opm_sv_decide(text,text,text,text,jsonb) to authenticated, service_role;

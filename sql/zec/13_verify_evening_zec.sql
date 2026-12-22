-- ============================================================
-- ZED East — شغّله على النادي (ZEC) فقط (آمن للتكرار)
-- تحقق الهوية للوردية المسائية: جلسة مستقلة لكل يوم (id = التاريخ + '-e')
-- بنفس الزون ونفس خطوات الصباحي، والمشرف الأول (hk_senior_supervisor) هو اللي بيصوّر.
-- ============================================================

-- 1) جلسة لكل (يوم، وردية) بدل جلسة واحدة لكل يوم
alter table public.verify_sessions add column if not exists shift text not null default 'morning';
alter table public.verify_sessions drop constraint if exists verify_sessions_date_key;
drop index if exists public.verify_sessions_date_key;
create unique index if not exists verify_sessions_date_shift_key on public.verify_sessions(date, shift);

-- 2) تسجيل وجوه الفريق (مشرف صباحي أو مشرف أول مسائي)
drop function if exists public.verify_enrol_team(date, jsonb, text, boolean, timestamptz);
create or replace function public.verify_enrol_team(p_day date, p_faces jsonb, p_gender text default null, p_append boolean default true, p_captured timestamptz default null, p_shift text default 'morning')
 returns jsonb
 language plpgsql
 security definer
 set search_path to 'public'
as $function$
declare
  v_uid uuid := auth.uid();
  v_role text;
  v_ts timestamptz;
  v_cairo timestamp;
  v_shift text := case when p_shift = 'evening' then 'evening' else 'morning' end;
  v_sid text;
  v_status text;
  v_w int; v_s int; v_added int := 0;
  f jsonb;
begin
  v_sid := case when v_shift = 'evening' then p_day::text || '-e' else p_day::text end;
  if v_uid is null then raise exception 'not authenticated'; end if;
  select role into v_role from public.profiles where id = v_uid and active is not false;
  if v_role is null or v_role not in ('supervisor','hk_senior_supervisor','admin','opm') then raise exception 'not allowed'; end if;
  if v_role = 'supervisor' and v_shift = 'evening' then raise exception 'not allowed'; end if;
  if v_role = 'hk_senior_supervisor' and v_shift = 'morning' then raise exception 'not allowed'; end if;

  v_ts := case when p_captured is not null
                and p_captured <= now() + interval '5 minutes'
                and p_captured > now() - interval '12 hours'
               then p_captured else now() end;
  v_cairo := v_ts at time zone 'Africa/Cairo';
  if v_role in ('supervisor','hk_senior_supervisor') then
    if v_cairo::date <> p_day then raise exception 'wrong day'; end if;
    if v_shift = 'morning' and v_cairo::time >= time '10:00' then raise exception 'enrolment closed at 10:00'; end if;
    if v_shift = 'evening' and (v_cairo::time < time '14:00' or v_cairo::time >= time '17:00') then raise exception 'evening enrolment window is 14:00-17:00'; end if;
  end if;

  insert into public.verify_sessions (id, date, status, shift) values (v_sid, p_day, 'enrolling', v_shift) on conflict do nothing;
  select status into v_status from public.verify_sessions where id::text = v_sid;
  if v_status = 'calling' then raise exception 'call in progress'; end if;
  if v_status = 'closed' then
    if v_role in ('supervisor','hk_senior_supervisor') then raise exception 'session closed'; end if;
    delete from public.verify_checks where session_id::text = v_sid;
    update public.verify_sessions
       set status='enrolling', summary=null, closed_at=null, call_started_by=null, call_started_at=null, call_deadline=null
     where id::text = v_sid;
  end if;

  if not coalesce(p_append, true) then
    delete from public.verify_faces
     where session_id::text = v_sid and kind = 'worker' and owner_id = v_uid;
  end if;

  for f in select * from jsonb_array_elements(coalesce(p_faces, '[]'::jsonb)) loop
    insert into public.verify_faces (id, session_id, date, kind, emb, thumb, owner_id, gender)
    values ('vf_' || substr(md5(random()::text || clock_timestamp()::text || v_added::text), 1, 12),
            v_sid, p_day, 'worker', f->'e', f->>'t', v_uid,
            case when f->>'g' in ('m','f') then f->>'g' else null end);
    v_added := v_added + 1;
  end loop;

  select count(*) filter (where kind = 'worker'), count(*) filter (where kind = 'supervisor')
    into v_w, v_s from public.verify_faces where session_id::text = v_sid;
  update public.verify_sessions set workers_count = v_w, supervisors_count = v_s where id::text = v_sid;
  if v_w > 0 and v_s > 0 then
    update public.verify_sessions set status = 'enrolled', enrolled_by = v_uid, enrolled_at = now()
     where id::text = v_sid and status in ('enrolling','enrolled');
  end if;
  return jsonb_build_object('workers', v_w, 'supervisors', v_s, 'added', v_added);
end $function$;

-- 3) مسح وجه (المشرف الأول المسائي كمان)
create or replace function public.verify_delete_face(p_id text, p_captured timestamptz default null)
 returns jsonb
 language plpgsql
 security definer
 set search_path to 'public'
as $function$
declare
  v_uid uuid := auth.uid();
  v_role text;
  v_face record;
  v_ts timestamptz;
  v_cairo timestamp;
  v_status text; v_shift text;
  v_w int; v_s int;
begin
  if v_uid is null then raise exception 'not authenticated'; end if;
  select role into v_role from public.profiles where id = v_uid and active is not false;
  if v_role is null or v_role not in ('supervisor','hk_senior_supervisor','admin','opm') then raise exception 'not allowed'; end if;

  select * into v_face from public.verify_faces where id = p_id;
  if not found then return jsonb_build_object('deleted', 0); end if;
  if v_face.kind <> 'worker' then raise exception 'only worker faces can be deleted here'; end if;

  select status, shift into v_status, v_shift from public.verify_sessions where id::text = v_face.session_id::text;
  if v_status in ('calling','closed') and v_role in ('supervisor','hk_senior_supervisor') then raise exception 'call already started'; end if;

  if v_role in ('supervisor','hk_senior_supervisor') then
    if v_face.owner_id is distinct from v_uid then raise exception 'not your face'; end if;
    v_ts := case when p_captured is not null and p_captured <= now() + interval '5 minutes' and p_captured > now() - interval '12 hours'
                 then p_captured else now() end;
    v_cairo := v_ts at time zone 'Africa/Cairo';
    if coalesce(v_shift,'morning') = 'evening' then
      if v_cairo::time < time '14:00' or v_cairo::time >= time '17:00' then raise exception 'evening enrolment window is 14:00-17:00'; end if;
    elsif v_cairo::time >= time '10:00' then raise exception 'enrolment closed at 10:00'; end if;
  end if;

  delete from public.verify_faces where id = p_id;

  select count(*) filter (where kind = 'worker'), count(*) filter (where kind = 'supervisor')
    into v_w, v_s from public.verify_faces where session_id::text = v_face.session_id::text;
  update public.verify_sessions set workers_count = v_w, supervisors_count = v_s where id::text = v_face.session_id::text;
  if v_w = 0 then
    update public.verify_sessions set status = 'enrolling' where id::text = v_face.session_id::text and status = 'enrolled';
  end if;
  return jsonb_build_object('deleted', 1, 'workers', v_w);
end $function$;

-- 4) الصلاحيات
do $$ declare r record; begin
  for r in select p.oid::regprocedure as sig from pg_proc p join pg_namespace n on n.oid=p.pronamespace
           where n.nspname='public' and p.proname in ('verify_enrol_team','verify_delete_face') loop
    execute format('revoke all on function %s from public', r.sig);
    execute format('grant execute on function %s to authenticated, service_role', r.sig);
  end loop;
end $$;

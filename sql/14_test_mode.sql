-- ============================================================
-- ZED East (Residential فقط — متشغلش على ZEC)
-- "وضع التجربة": الأدمن/OPM يفتحوا كل الأقفال الزمنية لمدة ساعة، وبعدها ترجع لوحدها من السيرفر.
-- الأقفال اللي بتتفتح: تسجيل الحضور، التوزيع، تسجيل وجوه العمالة (10 ص)، واعتماد المهام بعد قفلها.
-- آمن للتكرار.
-- ============================================================

create table if not exists public.test_mode (
  id int primary key default 1 check (id = 1),
  until timestamptz,
  set_by uuid
);
insert into public.test_mode(id, until) values (1, null) on conflict (id) do nothing;
alter table public.test_mode enable row level security;
drop policy if exists test_mode_sel on public.test_mode;
create policy test_mode_sel on public.test_mode for select to authenticated using (true);
grant select on public.test_mode to authenticated;

create or replace function public.test_mode_on() returns boolean
language sql stable security definer set search_path to 'public' as $$
  select coalesce((select until > now() from public.test_mode where id = 1), false)
$$;
grant execute on function public.test_mode_on() to authenticated, anon;

-- تشغيل/إيقاف: p_minutes > 0 يشغّل (أقصى 180)، 0 يوقّف
create or replace function public.set_test_mode(p_minutes int default 60) returns timestamptz
language plpgsql security definer set search_path to 'public' as $$
declare v_role text; v_until timestamptz;
begin
  select role into v_role from public.profiles where id = auth.uid() and active is not false;
  if v_role is null or v_role not in ('admin','opm') then raise exception 'Admins/OPM only'; end if;
  v_until := case when coalesce(p_minutes,0) > 0 then now() + (least(p_minutes,180) || ' minutes')::interval else null end;
  update public.test_mode set until = v_until, set_by = auth.uid() where id = 1;
  return v_until;
end $$;
grant execute on function public.set_test_mode(int) to authenticated;

-- نعدّل الدوال الموجودة (من غير ما نعيد كتابتها): نضيف "أو وضع التجربة شغّال" لكل قفل
do $$
declare r record; d text; n int := 0;
begin
  for r in select p.oid, p.proname from pg_proc p join pg_namespace ns on ns.oid = p.pronamespace
           where ns.nspname = 'public' and p.prokind = 'f'
             and pg_get_functiondef(p.oid) not like '%test_mode_on%'
             and ( pg_get_functiondef(p.oid) like '%مقفول دلوقتي%'
                or pg_get_functiondef(p.oid) like '%المهمة اتقفلت بعد الوقت%'
                or pg_get_functiondef(p.oid) like '%enrolment closed at 10:00%' )
  loop
    d := pg_get_functiondef(r.oid);
    -- التوزيع والحضور
    d := replace(d, $q$if auth.uid() is null or public.my_role() in ('admin','opm') then return coalesce(new, old); end if;$q$,
                    $q$if auth.uid() is null or public.my_role() in ('admin','opm') or public.test_mode_on() then return coalesce(new, old); end if;$q$);
    -- اعتماد المهمة بعد قفلها
    d := replace(d, $q$if r in ('admin','opm') then return new; end if;$q$,
                    $q$if r in ('admin','opm') or public.test_mode_on() then return new; end if;$q$);
    -- تسجيل الوجوه بعد 10 ص
    d := replace(d, $q$if v_cairo::time >= time '10:00' then raise exception 'enrolment closed at 10:00'; end if;$q$,
                    $q$if v_cairo::time >= time '10:00' and not public.test_mode_on() then raise exception 'enrolment closed at 10:00'; end if;$q$);
    if d like '%test_mode_on%' then execute d; n := n + 1; raise notice 'patched: %', r.proname; end if;
  end loop;
  raise notice 'functions patched: %', n;
end $$;

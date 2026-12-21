-- ============================================================
-- ZED East — دور "مشاهدة فقط" (viewer)
-- شغّله على Residential، وعلى ZEC لو عايز نفس الدور هناك. آمن للتكرار.
-- بيعمل: (1) يسمح بالدور في جدول profiles  (2) يدّي الدور قراءة كل الجداول
--        (3) يمنع أي إضافة/تعديل/حذف من الحساب ده على السيرفر نفسه (trigger على كل جدول)
-- ============================================================

-- 1) السماح بالدور الجديد في قيد role
do $$
declare c record; d text;
begin
  for c in select conname, pg_get_constraintdef(oid) as def from pg_constraint
           where conrelid = 'public.profiles'::regclass and contype = 'c' and pg_get_constraintdef(oid) like '%role%' and pg_get_constraintdef(oid) like '%admin%'
  loop
    if c.def like '%viewer%' then continue; end if;
    d := replace(c.def, '''admin''::text', '''admin''::text, ''viewer''::text');
    execute format('alter table public.profiles drop constraint %I', c.conname);
    execute format('alter table public.profiles add constraint %I %s', c.conname, d);
  end loop;
end $$;

-- 2) دالة المنع
create or replace function public.block_viewer_writes() returns trigger
language plpgsql security definer set search_path to 'public' as $$
begin
  if auth.uid() is not null and public.is_viewer() then
    raise exception 'حساب مشاهدة فقط — مفيش تعديل';
  end if;
  return coalesce(new, old);
end $$;

-- دالة SECURITY DEFINER لفحص الدور (لازم، عشان سياسة على جدول profiles مينفعش تقرا من profiles نفسه — بتعمل recursion)
create or replace function public.is_viewer() returns boolean
language sql stable security definer set search_path to 'public' as $$
  select exists (select 1 from public.profiles where id = auth.uid() and role = 'viewer')
$$;
grant execute on function public.is_viewer() to authenticated;

-- 3) trigger المنع + سياسة القراءة على كل جدول (ما عدا الإشعارات وتسجيل الدخول عشان الحساب يشتغل عادي)
do $$
declare t record;
begin
  for t in select c.relname, c.relrowsecurity from pg_class c join pg_namespace n on n.oid = c.relnamespace
           where n.nspname = 'public' and c.relkind = 'r'
  loop
    if t.relname not in ('notifications','push_subscriptions','login_events','audit_log') then
      execute format('drop trigger if exists aa_block_viewer on public.%I', t.relname);
      execute format('create trigger aa_block_viewer before insert or update or delete on public.%I for each row execute function public.block_viewer_writes()', t.relname);
    end if;
    if t.relrowsecurity then
      execute format('drop policy if exists viewer_select on public.%I', t.relname);
      execute format('create policy viewer_select on public.%I for select to authenticated using (public.is_viewer())', t.relname);
    end if;
  end loop;
end $$;

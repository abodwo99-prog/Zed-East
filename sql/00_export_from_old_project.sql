-- =====================================================================
-- شغّل ده على مشروع Supabase القديم (Zed West) → SQL Editor → Run
-- بيطلع نتيجة واحدة (خانة واحدة اسمها full_export) فيها كل الدوال + الـ triggers
-- + الـ RLS policies + الـ extensions + الـ cron jobs + الـ realtime.
-- اضغط على الخانة → Copy cell → الصقها في ملف نصي وابعتهولي.
-- =====================================================================
select concat_ws(E'\n\n',
  '-- ===== EXTENSIONS =====',
  (select coalesce(string_agg(format('create extension if not exists %I;', extname), E'\n' order by extname),'') from pg_extension where extname not in ('plpgsql')),

  '-- ===== SEQUENCES / VIEWS / TYPES =====',
  (select coalesce(string_agg(format('-- view: %s.%s', schemaname, viewname)||E'\n'||'create or replace view '||schemaname||'.'||viewname||' as '||definition, E'\n\n'),'') from pg_views where schemaname='public'),
  (select coalesce(string_agg(format('-- enum: %s = %s', t.typname, (select string_agg(e.enumlabel, ', ' order by e.enumsortorder) from pg_enum e where e.enumtypid=t.oid)), E'\n'),'') from pg_type t join pg_namespace n on n.oid=t.typnamespace where n.nspname='public' and t.typtype='e'),

  '-- ===== FUNCTIONS (RPC) =====',
  (select coalesce(string_agg(pg_get_functiondef(p.oid)||';', E'\n\n' order by p.proname),'') from pg_proc p join pg_namespace n on n.oid=p.pronamespace where n.nspname='public' and p.prokind in ('f','p')),

  '-- ===== FUNCTION GRANTS =====',
  (select coalesce(string_agg(format('-- %s: %s', p.proname, coalesce(array_to_string(p.proacl,','),'default (PUBLIC)')), E'\n' order by p.proname),'') from pg_proc p join pg_namespace n on n.oid=p.pronamespace where n.nspname='public' and p.prokind in ('f','p')),

  '-- ===== TRIGGERS =====',
  (select coalesce(string_agg(pg_get_triggerdef(t.oid)||';', E'\n' order by c.relname, t.tgname),'') from pg_trigger t join pg_class c on c.oid=t.tgrelid join pg_namespace n on n.oid=c.relnamespace where n.nspname='public' and not t.tgisinternal),

  '-- ===== RLS ENABLED TABLES =====',
  (select coalesce(string_agg(format('alter table public.%I enable row level security;', relname), E'\n' order by relname),'') from pg_class c join pg_namespace n on n.oid=c.relnamespace where n.nspname='public' and c.relkind='r' and c.relrowsecurity),

  '-- ===== RLS POLICIES =====',
  (select coalesce(string_agg(format('create policy %I on %I.%I as %s for %s to %s%s%s;', policyname, schemaname, tablename, permissive, cmd, array_to_string(roles,', '), case when qual is not null then ' using ('||qual||')' else '' end, case when with_check is not null then ' with check ('||with_check||')' else '' end), E'\n' order by tablename, policyname),'') from pg_policies where schemaname='public'),

  '-- ===== REALTIME TABLES =====',
  (select coalesce(string_agg(format('alter publication supabase_realtime add table public.%I;', tablename), E'\n' order by tablename),'') from pg_publication_tables where pubname='supabase_realtime' and schemaname='public'),

  '-- ===== STORAGE BUCKETS =====',
  (select coalesce(string_agg(format('-- bucket: %s (public=%s)', id, public), E'\n'),'') from storage.buckets),

  '-- ===== CRON JOBS =====',
  coalesce((select string_agg(format('select cron.schedule(%L, %L, %L);', jobname, schedule, command), E'\n') from cron.job),'-- (no pg_cron)')
) as full_export;

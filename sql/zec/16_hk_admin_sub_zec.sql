-- ============================================================
-- ZED East — النادي (ZEC) فقط: شغّله على مشروع Supabase بتاع النادي (مش السكني)
-- فترات بيكون فيها إداري HK بديل للمشرف الصباحي (الأدمن بس هو اللي يحدد/يحذف).
-- آمن للتكرار.
-- ============================================================
create table if not exists public.hk_admin_sub (
  id text primary key,
  from_date date not null,
  to_date date,
  note text,
  created_by uuid default auth.uid(),
  created_at timestamptz not null default now()
);
alter table public.hk_admin_sub enable row level security;
drop policy if exists hk_admin_sub_select on public.hk_admin_sub;
create policy hk_admin_sub_select on public.hk_admin_sub as permissive for select to authenticated using (true);
drop policy if exists hk_admin_sub_write on public.hk_admin_sub;
create policy hk_admin_sub_write on public.hk_admin_sub as permissive for all to authenticated
  using (my_role() = 'admin') with check (my_role() = 'admin');

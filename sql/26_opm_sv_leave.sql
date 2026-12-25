-- ============================================================
-- ZED East — شغّله على الاتنين: السكني والنادي (آمن للتكرار)
-- إجازة مشرف OPM (زي Zed West): وهو في إجازة اعتماداته بتقف ومبتطلعش لحد.
-- ============================================================
create table if not exists public.opm_sv_leave (
  id text primary key,
  user_id uuid not null,
  from_date date not null,
  to_date date,
  note text,
  created_by uuid default auth.uid(),
  created_at timestamptz not null default now()
);
create index if not exists opm_sv_leave_user_idx on public.opm_sv_leave(user_id, from_date);
alter table public.opm_sv_leave enable row level security;

drop policy if exists osl_select on public.opm_sv_leave;
create policy osl_select on public.opm_sv_leave as permissive for select to authenticated using (true);
drop policy if exists osl_write on public.opm_sv_leave;
create policy osl_write on public.opm_sv_leave as permissive for all to authenticated
  using (my_role() in ('admin','opm')) with check (my_role() in ('admin','opm'));

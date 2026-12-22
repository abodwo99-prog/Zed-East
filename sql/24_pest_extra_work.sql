-- ============================================================
-- ZED East — شغّله على الاتنين: السكني والنادي (آمن للتكرار)
-- أعمال مكافحة إضافية خارج الجدول: مشرف المكافحة يسجّل أي عمل تم في أي يوم زيادة عن الجدول.
-- ============================================================
create table if not exists public.pest_extra_work (
  id text primary key,
  date date not null,
  note text not null,
  created_by uuid default auth.uid(),
  created_by_name text,
  created_at timestamptz not null default now()
);
create index if not exists pest_extra_work_date_idx on public.pest_extra_work(date);
alter table public.pest_extra_work enable row level security;

drop policy if exists pex_select on public.pest_extra_work;
create policy pex_select on public.pest_extra_work as permissive for select to authenticated using (true);
drop policy if exists pex_insert on public.pest_extra_work;
create policy pex_insert on public.pest_extra_work as permissive for insert to authenticated
  with check (created_by = auth.uid() and my_role() in ('pest_sv','admin','opm'));
drop policy if exists pex_delete on public.pest_extra_work;
create policy pex_delete on public.pest_extra_work as permissive for delete to authenticated
  using ((created_by = auth.uid() and my_role() = 'pest_sv') or my_role() in ('admin','opm'));

do $$
begin
  if exists (select 1 from pg_proc where proname = 'block_viewer_writes') then
    drop trigger if exists aa_block_viewer on public.pest_extra_work;
    create trigger aa_block_viewer before insert or update or delete on public.pest_extra_work
      for each row execute function public.block_viewer_writes();
  end if;
end $$;

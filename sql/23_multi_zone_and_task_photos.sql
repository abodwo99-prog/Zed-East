-- ============================================================
-- ZED East — شغّله على الاتنين: السكني والنادي (آمن للتكرار)
-- 1) إصلاح خطأ "duplicate key ... hk_supervisor_assignments_date_shift_supervisor_id_key" لما بتوزّع أكتر من زون على نفس المشرف
-- 2) صور المهام المجدولة: المشرف يرفع صورة بعد ما يخلّص بنود القايمة (لحد 5 صور)
-- ============================================================

-- (1) المشرف على أكتر من زون: نشيل القيد القديم (سواء كان constraint أو index) ونحط بديل بالزون
alter table public.hk_supervisor_assignments drop constraint if exists hk_supervisor_assignments_date_shift_supervisor_id_key;
drop index if exists public.hk_supervisor_assignments_date_shift_supervisor_id_key;
create unique index if not exists hk_supervisor_assignments_unique_zone
  on public.hk_supervisor_assignments (date, shift, supervisor_id, coalesce(zone_id, 'units'));

-- (2) صور المهام
create table if not exists public.task_run_photos (
  id text primary key,
  run_id text not null references public.task_runs(id) on delete cascade,
  photo text not null,
  created_by uuid default auth.uid(),
  created_by_name text,
  created_at timestamptz not null default now()
);
create index if not exists task_run_photos_run_idx on public.task_run_photos(run_id);
alter table public.task_run_photos enable row level security;

drop policy if exists trp_select on public.task_run_photos;
create policy trp_select on public.task_run_photos as permissive for select to authenticated using (true);
drop policy if exists trp_insert on public.task_run_photos;
create policy trp_insert on public.task_run_photos as permissive for insert to authenticated
  with check (created_by = auth.uid() and my_role() in ('supervisor','hk_senior_supervisor','admin','opm','hk_manager','hk_admin'));
drop policy if exists trp_delete on public.task_run_photos;
create policy trp_delete on public.task_run_photos as permissive for delete to authenticated
  using (created_by = auth.uid() or my_role() in ('admin','opm'));

-- حساب المشاهدة (السكني فقط): ممنوع يكتب
do $$
begin
  if exists (select 1 from pg_proc where proname = 'block_viewer_writes') then
    drop trigger if exists aa_block_viewer on public.task_run_photos;
    create trigger aa_block_viewer before insert or update or delete on public.task_run_photos
      for each row execute function public.block_viewer_writes();
  end if;
end $$;

-- ============================================================
-- ZED East (السكني) — حل خطأ "task not found" في بنود "مشرف OPM ماخدش فيها قرار"
-- السبب: بنود مهمات الـ run بتاعها اتمسح (القائمة اتمسحت/اتعدّلت) فالعدّاد فضل من غير مهمة يتقرر عليها.
-- 1) ينضّف البنود اليتيمة الحالية  2) أي مسح لـ run بعد كده يمسح عدّاده تلقائي. آمن للتكرار.
-- ============================================================
delete from public.opm_due d
 where d.kind in ('task','task_missed')
   and not exists (select 1 from public.task_runs r where r.id = d.ref_id);

create or replace function public.tg_task_run_delete_due() returns trigger
language plpgsql security definer set search_path to 'public' as $$
begin
  delete from public.opm_due where kind in ('task','task_missed') and ref_id = old.id;
  return old;
end $$;
drop trigger if exists trg_task_run_delete_due on public.task_runs;
create trigger trg_task_run_delete_due after delete on public.task_runs
  for each row execute function public.tg_task_run_delete_due();

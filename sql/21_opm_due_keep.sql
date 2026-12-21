-- ============================================================
-- ZED East (السكني + النادي لو شغّال عليه OPM) — بنود "مشرف OPM ماخدش فيها قرار" ما تتمسحش لوحدها
-- كانت الدالة بتمسح أي بند عدّى عليه أكتر من 3 أيام. دلوقتي بيفضل لحد ما حد ياخد فيه قرار (والقرار هو اللي بيشيله).
-- آمن للتكرار.
-- ============================================================
create or replace function public.opm_due_alert() returns void language plpgsql security definer set search_path to 'public' as $f$
declare r record;
begin
  for r in update public.opm_due set alerted = true where due_at < now() and not alerted returning kind, ref_id, title, body loop
    perform public.zw_notify_role(array['admin','opm'], 'مشرف OPM ماخدش قرار', coalesce(r.title,'') || coalesce(' — ' || r.body,''), 'home', 'opm_overdue', r.ref_id);
  end loop;
end $f$;
revoke all on function public.opm_due_alert() from public, anon, authenticated;
grant execute on function public.opm_due_alert() to service_role;

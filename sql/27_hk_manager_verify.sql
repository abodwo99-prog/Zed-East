-- ============================================================
-- ZED East — شغّله على الاتنين: السكني والنادي (آمن للتكرار)
-- مدير HK يعمل تحقق الهوية كامل (زي الأدمن): يبدأ النداء، يشغّل المطابقة، يسجّل الوجوه.
-- ============================================================

-- 1) صلاحيات جدول النداءات (verify_checks)
drop policy if exists vc_ins on public.verify_checks;
create policy vc_ins on public.verify_checks as permissive for insert to authenticated
  with check (verify_role() in ('admin','opm','hk_manager'));
drop policy if exists vc_del on public.verify_checks;
create policy vc_del on public.verify_checks as permissive for delete to authenticated
  using (verify_role() in ('admin','opm','hk_manager'));
drop policy if exists vc_upd on public.verify_checks;
create policy vc_upd on public.verify_checks as permissive for update to authenticated
  using (verify_role() in ('admin','opm','hk_manager') or supervisor_id = auth.uid())
  with check (verify_role() in ('admin','opm','hk_manager') or supervisor_id = auth.uid());

-- 2) دوال التحقق اللي بتقصر الأدوار على admin/opm (المطابقة + حارس تعديل النتائج)
do $$
declare r record; d text; d2 text;
begin
  for r in select p.oid from pg_proc p join pg_namespace n on n.oid = p.pronamespace
            where n.nspname = 'public' and (p.proname like 'verify\_%' or p.proname like '%verify%check%') loop
    d := pg_get_functiondef(r.oid);
    d2 := replace(d, 'verify_role() not in (''admin'',''opm'')', 'verify_role() not in (''admin'',''opm'',''hk_manager'')');
    d2 := replace(d2, 'if r in (''admin'',''opm'') then return new;', 'if r in (''admin'',''opm'',''hk_manager'') then return new;');
    if d2 <> d then execute d2; end if;
  end loop;
end $$;

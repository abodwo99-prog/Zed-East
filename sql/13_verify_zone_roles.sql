-- ZED East (Residential) — يسمح لـ OPM ومدير HK بتحديد "زون المشروع" من الخريطة (كان للأدمن بس)
drop policy if exists vs_mgr on public.verify_settings;
create policy vs_mgr on public.verify_settings as PERMISSIVE for ALL to authenticated
  using (verify_role() in ('opm','hk_manager')) with check (verify_role() in ('opm','hk_manager'));

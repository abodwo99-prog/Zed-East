-- ============================================================
-- ZED East — شغّله على الاتنين: السكني والنادي (آمن للتكرار)
-- تحديد "زون المشروع" للأدمن وOPM فقط (شيلناه من مدير HK).
-- ============================================================
drop policy if exists vs_mgr on public.verify_settings;
create policy vs_mgr on public.verify_settings as permissive for all to authenticated
  using (verify_role() = 'opm') with check (verify_role() = 'opm');

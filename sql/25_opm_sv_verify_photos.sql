-- ============================================================
-- ZED East — شغّله على السكني فقط (النادي شغّل 12_opm_sv_verify_photos_zec) (آمن للتكرار)
-- مشرف OPM يشوف صور الوجوه ونتائج التحقق من الهوية (قراءة فقط).
-- ============================================================
drop policy if exists vf_sel_opm_sv on public.verify_faces;
create policy vf_sel_opm_sv on public.verify_faces as permissive for select to authenticated
  using (verify_role() = 'opm_sv');

drop policy if exists vc_sel_opm_sv on public.verify_checks;
create policy vc_sel_opm_sv on public.verify_checks as permissive for select to authenticated
  using (verify_role() = 'opm_sv');

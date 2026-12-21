-- ============================================================
-- ZED East — السكني: شغّله على مشروع Supabase بتاع السكني بس
-- بيمسح الزونات من رقم 4 وطالع (مع ربط المهام بيها وتوزيعات المشرفين القديمة المرتبطة بيها).
-- الزونات قبل رقم 4 وقوايم المهام نفسها ما بتتمسحش (القوايم بتبقى من غير زون). تقدر تزوّد زونات بعدين بزرار "إضافة زون جديد" في شاشة الزونات.
-- آمن للتكرار.
-- ============================================================
begin;
delete from public.hk_zone_tasks where zone_id in (select id from public.hk_zones where number >= 4);
delete from public.hk_zone_assignments where zone_id in (select id from public.hk_zones where number >= 4);
delete from public.hk_supervisor_assignments where zone_id in (select id from public.hk_zones where number >= 4);
delete from public.hk_zones where number >= 4;
commit;

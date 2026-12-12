# Zed East — Ora Soft Services Operations

نسخة طبق الأصل من نظام Zed West بعد تغيير كل الأسماء إلى Zed East، وبدون أي بيانات تشغيلية
(وحدات، عملاء، مهام مجدولة، حضور، طلبات، مستخدمين...).

## الصفحات
- `index.html` — النظام الأساسي
- `request.html` — صفحة طلب الأوردر العامة للعملاء (بتستخدم دوال `public_req_*`)
- `rfp/index.html` + قوالب `.docx` — مولّد الـ RFP لمشروع Zed East (و Zed East Club) فقط
- `sw.js`, `manifest.json`, الأيقونات والمكتبات: الأصلية بنفس الإصدارات

## ترتيب الإعداد (Supabase → SQL Editor، شغّل كل ملف كامل بالترتيب)
1. `sql/01_schema.sql` — الجداول (فاضية) + كل الـ indexes الأصلية
2. `sql/02_functions_triggers.sql` — الدوال (RPC) والـ triggers وصلاحيات التنفيذ (ملف كبير، ممكن ياخد ثواني)
3. `sql/03_rls_policies.sql` — الـ RLS والـ policies (207 policy)
4. `sql/04_realtime_and_cron.sql` — Realtime والمهام المجدولة. لو ظهر خطأ pg_cron/pg_net: فعّلهم من Database → Extensions وشغّل الملف تاني
5. `sql/06_grants.sql` — **مهم**: صلاحيات الـ Data API (من 2026 Supabase مبتدّيش صلاحيات تلقائية للجداول). من غيره الموقع بيفضل على "جارِ التحميل". شغّله بعد 04.
5. Edge Functions — الكود في `supabase/functions/` (الـ Dashboard → Edge Functions → Create → الصق `index.ts` → Deploy):
   - `qr-auth` — **اقفل Verify JWT** (تسجيل الدخول بالـ QR بيتنادى من غير جلسة)
   - `admin-users` و`daily-report` و`send-push` — Verify JWT يفضل شغّال
   - `emergency-notify` — مش مطلوبة: شاشة بلاغ الطوارئ مش ظاهرة في أي قايمة في النسخة دي، فمتنشرهاش
   - الـ Secrets (Edge Functions → Secrets): لـ `send-push` بس: `VAPID_PUBLIC_KEY` و`VAPID_PRIVATE_KEY` و`VAPID_SUBJECT` (مثال `mailto:you@example.com`).
     ولّدهم بـ `npx web-push generate-vapid-keys` وحط المفتاح العام كمان في `index.html` (`VAPID_PUBLIC_KEY`). باقي المتغيرات بتتحط تلقائيًا.
6. Webhook الإشعارات: Dashboard → Database → Webhooks → Table `notifications` / Insert / Edge Function `send-push` (تفاصيل في `sql/05_push_webhook_TEMPLATE.sql`)
7. سجّل أول مستخدم من Authentication → Users: **أول مستخدم بيبقى admin تلقائيًا**، والباقي supervisor لحد ما تغيّر دورهم
8. حط `SUPABASE_URL` و`SUPABASE_ANON_KEY` في: `index.html` و`request.html` و`rfp/index.html`
   (دوّر على `YOUR-PROJECT-REF` و`YOUR-ANON-OR-PUBLISHABLE-KEY`)
9. GitHub: ارفع كل الملفات → Settings → Pages → Deploy from `main` / root

ملف `00_export_from_old_project.sql` استعلام تصدير من المشروع القديم (مش بتتشغل على الجديد).

## فروق عن النظام الأصلي
- `units_master`: RLS اتفعّل (قراءة للمسجّلين، تعديل للإدارة/OPM) — في الأصل كان مقفول الحماية.
- Webhook الإشعارات (كان فيه مفتاح service_role مكتوب جواه) اتشال وبقى قالب فاضي في الملف 05.

## Placeholders لسه محتاجة
- لوجو Zed East الجديد: دالة `zedLogo()` (SVG) داخل `index.html` + `icon-192.png` / `icon-512.png`.
- `VAPID_PUBLIC_KEY` للإشعارات (اختياري).

## الموردين
مفيش أي مورد جاهز في النظام. أضفهم من جوه النظام (جدول `suppliers` فاضي).

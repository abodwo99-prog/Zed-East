# ZEC Operations — خطوات الإعداد (قاعدة بيانات منفصلة)

النظام دلوقتي بيفتح على شاشة اختيار: **Residential** (الشغّال) و **ZEC Operations**.
كل قسم له مشروع Supabase مستقل (يوزرات + بيانات منفصلة تمامًا). ZEC محتاج مشروع Supabase جديد:

1. **مشروع جديد** على Supabase باسم `ZEC Operations`. احفظ الـ Database Password.
2. **SQL Editor** — شغّل بالترتيب نفس ملفات `sql/`: `01_schema` ← `02_functions_triggers` ← `03_rls_policies` ← `04_realtime_and_cron` ← `06_grants`.
   (مش محتاج ملفات الوحدات `sql/units/` ولا `07_invoice_no`: ZEC مفيهوش خدمة مدفوعة ولا موردين.)
3. **Edge Functions**: انشر نفس الـ 4 (`admin-users`, `qr-auth`, `daily-report`, `send-push`) على المشروع الجديد، والـ `qr-auth` بـ `verify_jwt=false`.
4. **Secrets** (لو هتفعّل الإشعارات): `VAPID_PUBLIC_KEY` / `VAPID_PRIVATE_KEY` / `VAPID_SUBJECT`، ثم شغّل `sql/zec/05_push_trigger_zec.sql` بعد ما تبدّل `ZEC-PROJECT-REF` و `ZEC_ANON_KEY`.
5. **أول يوزر** في Authentication → Users (بيبقى Admin تلقائي).
6. ابعتلي **Project URL** و **anon key** بتوع مشروع ZEC وأنا بحطهم في `SITES.zec` داخل `index.html` (أو غيّرهم بنفسك في أول الكود).

## اللي موجود في ZEC
الرئيسية (هيكل التوزيع اليومي + المهام المجدولة + الرسومات) · مكافحة الحشرات (مهام فقط، من غير خدمة مدفوعة) · نظافة الواجهات · التحقق من الهوية · التوزيع اليومي · الحضور · الشكاوى · Admin Panel (الزونات، التقارير، المهمات المجدولة، المستخدمون، سجل النشاط).

## ملاحظات
- شاشة الاختيار بتظهر كل ما تفتح النظام. زرار **⇄ القسم** في الشريط العلوي بيرجّعك ليها.
- نظافة الواجهات اتشالت من Residential وبقت في ZEC فقط.

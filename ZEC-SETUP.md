# ZEC Operations — خطوات الإعداد (قاعدة بيانات منفصلة)

النظام دلوقتي بيفتح على شاشة اختيار: **Residential** (الشغّال) و **ZEC Operations**.
كل قسم له مشروع Supabase مستقل (يوزرات + بيانات منفصلة تمامًا). ZEC محتاج مشروع Supabase جديد:

1. **مشروع جديد** على Supabase باسم `ZEC Operations`. احفظ الـ Database Password.
2. **SQL Editor** — شغّل بالترتيب نفس ملفات `sql/`: `01_schema` ← `02_functions_triggers` ← `03_rls_policies` ← `04_realtime_and_cron` ← `06_grants`.
   (مش محتاج ملفات الوحدات `sql/units/` ولا `07_invoice_no`: ZEC مفيهوش خدمة مدفوعة ولا موردين.)
3. **Edge Functions**: انشر الـ 5 (`admin-users`, `qr-auth`, `daily-report`, `send-push`, `sso-bridge`) على مشروع ZEC، والـ `qr-auth` و`sso-bridge` بـ `verify_jwt=false`.
4. **Secrets** (لو هتفعّل الإشعارات): `VAPID_PUBLIC_KEY` / `VAPID_PRIVATE_KEY` / `VAPID_SUBJECT`، ثم شغّل `sql/zec/05_push_trigger_zec.sql` بعد ما تبدّل `ZEC-PROJECT-REF` و `ZEC_ANON_KEY`.
5. **أول يوزر** في Authentication → Users (بيبقى Admin تلقائي).
6. ابعتلي **Project URL** و **anon key** بتوع مشروع ZEC وأنا بحطهم في `SITES.zec` داخل `index.html` (أو غيّرهم بنفسك في أول الكود).

## اللي موجود في ZEC
الرئيسية (هيكل التوزيع اليومي + المهام المجدولة + الرسومات) · مكافحة الحشرات (مهام فقط، من غير خدمة مدفوعة) · نظافة الواجهات · التحقق من الهوية · التوزيع اليومي · الحضور · الشكاوى · Admin Panel (الزونات، التقارير، المهمات المجدولة، المستخدمون، سجل النشاط).

## ملاحظات
- شاشة الاختيار بتظهر كل ما تفتح النظام. زرار **⇄ القسم** في الشريط العلوي بيرجّعك ليها.
- نظافة الواجهات اتشالت من Residential وبقت في ZEC فقط.

## الدخول الموحّد (SSO) من Residential إلى ZEC
- اللي مسجّل دخول على Residential بيدوس على كارت ZEC فيدخل مباشرة من غير باسورد تاني.
- الشرط: يكون له حساب **بنفس الإيميل** على ZEC (بيتضاف من Admin Panel ثم المستخدمون في ZEC، وبتتحدد صلاحيته هناك). مفيش حساب = بيظهرله "مفيش حساب ليك على ZEC".
- لو مفتوحش من Residential، شاشة دخول ZEC بتقبل نفس إيميل وباسورد Residential.
- لو سجّل خروج من ZEC بيرجع لشاشة الدخول، ولما يدوس على كارت ZEC تاني من شاشة الاختيار بيدخل أوتوماتيك.
- الأدمن الأول على ZEC: اعمله يدويًا من Authentication → Users **بنفس إيميل حسابك على Residential**.

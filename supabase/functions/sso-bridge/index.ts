// Supabase Edge Function: sso-bridge  (يُنشر على مشروع ZEC فقط)
// بيخلي مستخدم Residential المسجّل دخول يدخل ZEC من غير باسورد تاني:
//   1) بياخد access_token بتاع Residential، ويتأكد منه من مشروع Residential نفسه.
//   2) بيدوّر على نفس الإيميل في profiles بتاع ZEC (لازم يكون موجود ونشط).
//   3) بيطلّع token_hash لجلسة ZEC (زي qr-auth)، والـ client بيعمل verifyOtp.
// نشر:  supabase functions deploy sso-bridge --no-verify-jwt   (أو من الداشبورد: اقفل Verify JWT)
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

// رابط ومفتاح anon بتوع Residential (عامّين، مش أسرار). تقدر تغيّرهم من Secrets: RES_SUPABASE_URL / RES_SUPABASE_ANON_KEY
const RES_URL = Deno.env.get("RES_SUPABASE_URL") || "https://vtuhfzntevjuhhbhqdhu.supabase.co";
const RES_KEY = Deno.env.get("RES_SUPABASE_ANON_KEY") || "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InZ0dWhmem50ZXZqdWhoYmhxZGh1Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTY3MzQ5MjksImV4cCI6MjExMjMxMDkyOX0.XlbpG8zLyDRAjOg6BtlP00s6zM9VLQuEoW3pMm3FUSY";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};
const json = (b: unknown, s = 200) =>
  new Response(JSON.stringify(b), { status: s, headers: { ...cors, "Content-Type": "application/json" } });

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  try {
    const body = await req.json().catch(() => ({}));
    const accessToken = String(body.access_token || "");
    if (accessToken.length < 20) return json({ error: "غير مصرح" }, 400);

    // 1) تحقق من مستخدم Residential
    const r = await fetch(RES_URL + "/auth/v1/user", {
      headers: { apikey: RES_KEY, Authorization: "Bearer " + accessToken },
    });
    if (!r.ok) return json({ error: "جلسة Residential غير صالحة، سجّل دخول تاني" }, 401);
    const ru = await r.json().catch(() => ({}));
    const email = String(ru?.email || "").trim().toLowerCase();
    if (!email || !(ru?.email_confirmed_at || ru?.confirmed_at)) return json({ error: "الحساب غير مؤكد" }, 401);

    // 2) نفس الإيميل لازم يكون له حساب نشط على ZEC
    const admin = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!,
      { auth: { persistSession: false } },
    );
    const { data: prof } = await admin.from("profiles").select("id,active").ilike("email", email).maybeSingle();
    if (!prof) return json({ error: "مفيش حساب ليك على ZEC. اطلب من الإدارة تضيفك." }, 403);
    if (prof.active === false) return json({ error: "حسابك على ZEC موقوف، تواصل مع الإدارة" }, 403);

    const { data: u, error: ue } = await admin.auth.admin.getUserById(prof.id);
    if (ue || !u?.user?.email) return json({ error: "تعذّر إيجاد الحساب" }, 500);

    // 3) جلسة ZEC
    const { data: link, error: le } = await admin.auth.admin.generateLink({ type: "magiclink", email: u.user.email });
    const hashed = link?.properties?.hashed_token;
    if (le || !hashed) return json({ error: "تعذّر إنشاء جلسة الدخول" }, 500);
    return json({ token_hash: hashed });
  } catch (e) {
    return json({ error: String((e as Error).message || e) }, 500);
  }
});

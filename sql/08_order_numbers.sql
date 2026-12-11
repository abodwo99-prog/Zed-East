-- Zed East — رقم تسلسلي لكل أوردر
--   الخدمة المدفوعة  → PS-0001, PS-0002 ...   (paid_service_orders.order_no)
--   وحدات التسليم   → DL-0001, DL-0002 ...   (delivery_units.order_no)
-- بيتولّد تلقائيًا في قاعدة البيانات لأي أوردر جديد (من الواجهة أو الرفع بالجملة أو الـ RPC).
-- الأوردرات القديمة بتتّرقّم حسب تاريخ الإنشاء. آمن تشغّله أكتر من مرة.

create sequence if not exists public.paid_order_no_seq;
create sequence if not exists public.delivery_order_no_seq;

alter table public.paid_service_orders add column if not exists order_no bigint;
alter table public.delivery_units      add column if not exists order_no bigint;

-- ترقيم الأوردرات القديمة (اللي لسه من غير رقم) بعد آخر رقم موجود
with n as (select id, row_number() over (order by created_at nulls last, id) rn from public.paid_service_orders where order_no is null)
update public.paid_service_orders t set order_no = n.rn + (select coalesce(max(order_no),0) from public.paid_service_orders) from n where t.id = n.id;
with n as (select id, row_number() over (order by created_at nulls last, id) rn from public.delivery_units where order_no is null)
update public.delivery_units t set order_no = n.rn + (select coalesce(max(order_no),0) from public.delivery_units) from n where t.id = n.id;

select setval('public.paid_order_no_seq',     (select coalesce(max(order_no),0)+1 from public.paid_service_orders), false);
select setval('public.delivery_order_no_seq', (select coalesce(max(order_no),0)+1 from public.delivery_units), false);

alter table public.paid_service_orders alter column order_no set default nextval('public.paid_order_no_seq');
alter table public.delivery_units      alter column order_no set default nextval('public.delivery_order_no_seq');

create unique index if not exists paid_service_orders_order_no_key on public.paid_service_orders(order_no);
create unique index if not exists delivery_units_order_no_key      on public.delivery_units(order_no);

-- الرقم ثابت: ما يتغيّرش بالتعديل
create or replace function public.keep_order_no() returns trigger language plpgsql as $f$
begin
  if tg_op = 'UPDATE' and old.order_no is not null then new.order_no := old.order_no; end if;
  return new;
end $f$;
drop trigger if exists trg_keep_order_no on public.paid_service_orders;
create trigger trg_keep_order_no before update on public.paid_service_orders for each row execute function public.keep_order_no();
drop trigger if exists trg_keep_order_no on public.delivery_units;
create trigger trg_keep_order_no before update on public.delivery_units for each row execute function public.keep_order_no();

grant usage, select on sequence public.paid_order_no_seq, public.delivery_order_no_seq to authenticated, service_role;

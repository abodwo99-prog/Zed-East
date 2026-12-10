-- Zed East — إضافة رقم الفاتورة لفواتير الموردين (شغّله مرة واحدة في SQL Editor قبل رفع index.html الجديد)
alter table public.supplier_invoices add column if not exists invoice_no text;

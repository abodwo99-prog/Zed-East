-- ============================================================
-- ZED East — النادي (ZEC) فقط: شغّله على مشروع Supabase بتاع النادي (مش السكني)
-- 1) تاسكات التأسيس الأسبوعية (zt-%) كلها صباحي فقط
-- 2) قايمة المتابعة الدورية (12 بند) يومية وفي الورديتين (صباحي + مسائي). آمن للتكرار.
-- ============================================================
begin;
update public.task_lists set shift = 'morning' where id like 'zt-%';
insert into public.task_lists(id,name,shift,active,frequency,repeat_day) values ('zf-daily-1','المتابعة الدورية','both',true,'daily',null) on conflict (id) do nothing;
insert into public.task_items(id,list_id,name,position,active) values ('zf-daily-1-01','zf-daily-1','كنس وسحب البوابة الإلكترونية',1,true) on conflict (id) do nothing;
insert into public.task_items(id,list_id,name,position,active) values ('zf-daily-1-02','zf-daily-1','تلميع البوابة الاستانلس',2,true) on conflict (id) do nothing;
insert into public.task_items(id,list_id,name,position,active) values ('zf-daily-1-03','zf-daily-1','داست أعمدة الإنارة والباسكات وتجميع الرابيش',3,true) on conflict (id) do nothing;
insert into public.task_items(id,list_id,name,position,active) values ('zf-daily-1-04','zf-daily-1','التشيك على غرفة تغيير الملابس',4,true) on conflict (id) do nothing;
insert into public.task_items(id,list_id,name,position,active) values ('zf-daily-1-05','zf-daily-1','التشيك على المكاتب الإدارية',5,true) on conflict (id) do nothing;
insert into public.task_items(id,list_id,name,position,active) values ('zf-daily-1-06','zf-daily-1','عمل داست على اللوحات الإعلانية',6,true) on conflict (id) do nothing;
insert into public.task_items(id,list_id,name,position,active) values ('zf-daily-1-07','zf-daily-1','كنس وعمل البوابة الخلفية',7,true) on conflict (id) do nothing;
insert into public.task_items(id,list_id,name,position,active) values ('zf-daily-1-08','zf-daily-1','كنس البركينج وعمل letar لأحواض الزراعة',8,true) on conflict (id) do nothing;
insert into public.task_items(id,list_id,name,position,active) values ('zf-daily-1-09','zf-daily-1','عمل داست على الجلسات الخشبية',9,true) on conflict (id) do nothing;
insert into public.task_items(id,list_id,name,position,active) values ('zf-daily-1-10','zf-daily-1','عمل داست على التكييفات ومسح الجلسات الرخام',10,true) on conflict (id) do nothing;
insert into public.task_items(id,list_id,name,position,active) values ('zf-daily-1-11','zf-daily-1','العمل على إزالة البقع من الأرضيات',11,true) on conflict (id) do nothing;
insert into public.task_items(id,list_id,name,position,active) values ('zf-daily-1-12','zf-daily-1','عمل كنس وداست وتفريغ الباسكات من منطقة المطاعم',12,true) on conflict (id) do nothing;
commit;

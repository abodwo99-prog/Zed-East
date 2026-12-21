-- ============================================================
-- ZED East — النادي (ZEC) فقط: شغّله على مشروع Supabase بتاع النادي (مش السكني)
-- 1) التاسكات اليومية (12 تاسك): كل تاسك في قايمة لوحدها، مرتين:
--      صباحي  09:00 → 15:00   |   مسائي  من 15:00 على مدار الوردية (من غير وقت قفل)
-- 2) تاسكات التأسيس الأسبوعية الصباحية (zt-%): 09:00 → 15:00
-- 3) قايمة 'المتابعة الدورية' القديمة (12 بند في قايمة واحدة) بتتقفل (active=false) عشان ما تتكررش
-- آمن للتكرار.
-- ============================================================
begin;
update public.task_lists set open_time = '09:00', close_time = '15:00' where id like 'zt-%';
update public.task_lists set active = false where id in ('zf-daily-1','zf-daily-2','zf-daily-1-ev');
insert into public.task_lists(id,name,shift,active,frequency,repeat_day,open_time,close_time) values ('zf-m-01','كنس وسحب البوابة الإلكترونية — صباحي','morning',true,'daily',null,'09:00','15:00') on conflict (id) do nothing;
insert into public.task_items(id,list_id,name,position,active) values ('zf-m-01-01','zf-m-01','كنس وسحب البوابة الإلكترونية',1,true) on conflict (id) do nothing;
insert into public.task_lists(id,name,shift,active,frequency,repeat_day,open_time,close_time) values ('zf-m-02','تلميع البوابة الاستانلس — صباحي','morning',true,'daily',null,'09:00','15:00') on conflict (id) do nothing;
insert into public.task_items(id,list_id,name,position,active) values ('zf-m-02-01','zf-m-02','تلميع البوابة الاستانلس',1,true) on conflict (id) do nothing;
insert into public.task_lists(id,name,shift,active,frequency,repeat_day,open_time,close_time) values ('zf-m-03','داست أعمدة الإنارة والباسكات وتجميع الرابيش — صباحي','morning',true,'daily',null,'09:00','15:00') on conflict (id) do nothing;
insert into public.task_items(id,list_id,name,position,active) values ('zf-m-03-01','zf-m-03','داست أعمدة الإنارة والباسكات وتجميع الرابيش',1,true) on conflict (id) do nothing;
insert into public.task_lists(id,name,shift,active,frequency,repeat_day,open_time,close_time) values ('zf-m-04','التشيك على غرفة تغيير الملابس — صباحي','morning',true,'daily',null,'09:00','15:00') on conflict (id) do nothing;
insert into public.task_items(id,list_id,name,position,active) values ('zf-m-04-01','zf-m-04','التشيك على غرفة تغيير الملابس',1,true) on conflict (id) do nothing;
insert into public.task_lists(id,name,shift,active,frequency,repeat_day,open_time,close_time) values ('zf-m-05','التشيك على المكاتب الإدارية — صباحي','morning',true,'daily',null,'09:00','15:00') on conflict (id) do nothing;
insert into public.task_items(id,list_id,name,position,active) values ('zf-m-05-01','zf-m-05','التشيك على المكاتب الإدارية',1,true) on conflict (id) do nothing;
insert into public.task_lists(id,name,shift,active,frequency,repeat_day,open_time,close_time) values ('zf-m-06','عمل داست على اللوحات الإعلانية — صباحي','morning',true,'daily',null,'09:00','15:00') on conflict (id) do nothing;
insert into public.task_items(id,list_id,name,position,active) values ('zf-m-06-01','zf-m-06','عمل داست على اللوحات الإعلانية',1,true) on conflict (id) do nothing;
insert into public.task_lists(id,name,shift,active,frequency,repeat_day,open_time,close_time) values ('zf-m-07','كنس وعمل البوابة الخلفية — صباحي','morning',true,'daily',null,'09:00','15:00') on conflict (id) do nothing;
insert into public.task_items(id,list_id,name,position,active) values ('zf-m-07-01','zf-m-07','كنس وعمل البوابة الخلفية',1,true) on conflict (id) do nothing;
insert into public.task_lists(id,name,shift,active,frequency,repeat_day,open_time,close_time) values ('zf-m-08','كنس البركينج وعمل letar لأحواض الزراعة — صباحي','morning',true,'daily',null,'09:00','15:00') on conflict (id) do nothing;
insert into public.task_items(id,list_id,name,position,active) values ('zf-m-08-01','zf-m-08','كنس البركينج وعمل letar لأحواض الزراعة',1,true) on conflict (id) do nothing;
insert into public.task_lists(id,name,shift,active,frequency,repeat_day,open_time,close_time) values ('zf-m-09','عمل داست على الجلسات الخشبية — صباحي','morning',true,'daily',null,'09:00','15:00') on conflict (id) do nothing;
insert into public.task_items(id,list_id,name,position,active) values ('zf-m-09-01','zf-m-09','عمل داست على الجلسات الخشبية',1,true) on conflict (id) do nothing;
insert into public.task_lists(id,name,shift,active,frequency,repeat_day,open_time,close_time) values ('zf-m-10','عمل داست على التكييفات ومسح الجلسات الرخام — صباحي','morning',true,'daily',null,'09:00','15:00') on conflict (id) do nothing;
insert into public.task_items(id,list_id,name,position,active) values ('zf-m-10-01','zf-m-10','عمل داست على التكييفات ومسح الجلسات الرخام',1,true) on conflict (id) do nothing;
insert into public.task_lists(id,name,shift,active,frequency,repeat_day,open_time,close_time) values ('zf-m-11','العمل على إزالة البقع من الأرضيات — صباحي','morning',true,'daily',null,'09:00','15:00') on conflict (id) do nothing;
insert into public.task_items(id,list_id,name,position,active) values ('zf-m-11-01','zf-m-11','العمل على إزالة البقع من الأرضيات',1,true) on conflict (id) do nothing;
insert into public.task_lists(id,name,shift,active,frequency,repeat_day,open_time,close_time) values ('zf-m-12','عمل كنس وداست وتفريغ الباسكات من منطقة المطاعم — صباحي','morning',true,'daily',null,'09:00','15:00') on conflict (id) do nothing;
insert into public.task_items(id,list_id,name,position,active) values ('zf-m-12-01','zf-m-12','عمل كنس وداست وتفريغ الباسكات من منطقة المطاعم',1,true) on conflict (id) do nothing;
insert into public.task_lists(id,name,shift,active,frequency,repeat_day,open_time,close_time) values ('zf-e-01','كنس وسحب البوابة الإلكترونية — مسائي','evening',true,'daily',null,'15:00',null) on conflict (id) do nothing;
insert into public.task_items(id,list_id,name,position,active) values ('zf-e-01-01','zf-e-01','كنس وسحب البوابة الإلكترونية',1,true) on conflict (id) do nothing;
insert into public.task_lists(id,name,shift,active,frequency,repeat_day,open_time,close_time) values ('zf-e-02','تلميع البوابة الاستانلس — مسائي','evening',true,'daily',null,'15:00',null) on conflict (id) do nothing;
insert into public.task_items(id,list_id,name,position,active) values ('zf-e-02-01','zf-e-02','تلميع البوابة الاستانلس',1,true) on conflict (id) do nothing;
insert into public.task_lists(id,name,shift,active,frequency,repeat_day,open_time,close_time) values ('zf-e-03','داست أعمدة الإنارة والباسكات وتجميع الرابيش — مسائي','evening',true,'daily',null,'15:00',null) on conflict (id) do nothing;
insert into public.task_items(id,list_id,name,position,active) values ('zf-e-03-01','zf-e-03','داست أعمدة الإنارة والباسكات وتجميع الرابيش',1,true) on conflict (id) do nothing;
insert into public.task_lists(id,name,shift,active,frequency,repeat_day,open_time,close_time) values ('zf-e-04','التشيك على غرفة تغيير الملابس — مسائي','evening',true,'daily',null,'15:00',null) on conflict (id) do nothing;
insert into public.task_items(id,list_id,name,position,active) values ('zf-e-04-01','zf-e-04','التشيك على غرفة تغيير الملابس',1,true) on conflict (id) do nothing;
insert into public.task_lists(id,name,shift,active,frequency,repeat_day,open_time,close_time) values ('zf-e-05','التشيك على المكاتب الإدارية — مسائي','evening',true,'daily',null,'15:00',null) on conflict (id) do nothing;
insert into public.task_items(id,list_id,name,position,active) values ('zf-e-05-01','zf-e-05','التشيك على المكاتب الإدارية',1,true) on conflict (id) do nothing;
insert into public.task_lists(id,name,shift,active,frequency,repeat_day,open_time,close_time) values ('zf-e-06','عمل داست على اللوحات الإعلانية — مسائي','evening',true,'daily',null,'15:00',null) on conflict (id) do nothing;
insert into public.task_items(id,list_id,name,position,active) values ('zf-e-06-01','zf-e-06','عمل داست على اللوحات الإعلانية',1,true) on conflict (id) do nothing;
insert into public.task_lists(id,name,shift,active,frequency,repeat_day,open_time,close_time) values ('zf-e-07','كنس وعمل البوابة الخلفية — مسائي','evening',true,'daily',null,'15:00',null) on conflict (id) do nothing;
insert into public.task_items(id,list_id,name,position,active) values ('zf-e-07-01','zf-e-07','كنس وعمل البوابة الخلفية',1,true) on conflict (id) do nothing;
insert into public.task_lists(id,name,shift,active,frequency,repeat_day,open_time,close_time) values ('zf-e-08','كنس البركينج وعمل letar لأحواض الزراعة — مسائي','evening',true,'daily',null,'15:00',null) on conflict (id) do nothing;
insert into public.task_items(id,list_id,name,position,active) values ('zf-e-08-01','zf-e-08','كنس البركينج وعمل letar لأحواض الزراعة',1,true) on conflict (id) do nothing;
insert into public.task_lists(id,name,shift,active,frequency,repeat_day,open_time,close_time) values ('zf-e-09','عمل داست على الجلسات الخشبية — مسائي','evening',true,'daily',null,'15:00',null) on conflict (id) do nothing;
insert into public.task_items(id,list_id,name,position,active) values ('zf-e-09-01','zf-e-09','عمل داست على الجلسات الخشبية',1,true) on conflict (id) do nothing;
insert into public.task_lists(id,name,shift,active,frequency,repeat_day,open_time,close_time) values ('zf-e-10','عمل داست على التكييفات ومسح الجلسات الرخام — مسائي','evening',true,'daily',null,'15:00',null) on conflict (id) do nothing;
insert into public.task_items(id,list_id,name,position,active) values ('zf-e-10-01','zf-e-10','عمل داست على التكييفات ومسح الجلسات الرخام',1,true) on conflict (id) do nothing;
insert into public.task_lists(id,name,shift,active,frequency,repeat_day,open_time,close_time) values ('zf-e-11','العمل على إزالة البقع من الأرضيات — مسائي','evening',true,'daily',null,'15:00',null) on conflict (id) do nothing;
insert into public.task_items(id,list_id,name,position,active) values ('zf-e-11-01','zf-e-11','العمل على إزالة البقع من الأرضيات',1,true) on conflict (id) do nothing;
insert into public.task_lists(id,name,shift,active,frequency,repeat_day,open_time,close_time) values ('zf-e-12','عمل كنس وداست وتفريغ الباسكات من منطقة المطاعم — مسائي','evening',true,'daily',null,'15:00',null) on conflict (id) do nothing;
insert into public.task_items(id,list_id,name,position,active) values ('zf-e-12-01','zf-e-12','عمل كنس وداست وتفريغ الباسكات من منطقة المطاعم',1,true) on conflict (id) do nothing;
commit;

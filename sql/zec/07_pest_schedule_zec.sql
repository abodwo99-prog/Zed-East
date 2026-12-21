-- ============================================================
-- ZED East — النادي (ZEC) فقط: شغّله على مشروع Supabase بتاع النادي (مش السكني)
-- بيمسح كل جدول المكافحة القديم (البنود + علامات التنفيذ) ويضيف 7 بنود كل يوم: الأحد + الثلاثاء + الأربعاء
-- للمرحلتين (Early Package و Full Operation Phase). الوقت: 09:00–14:00 صباحي (تعدّله من 'تعديل الجدول' لو مختلف).
-- ترقيم الأيام في الجدول: 0=السبت 1=الأحد 2=الاثنين 3=الثلاثاء 4=الأربعاء 5=الخميس 6=الجمعة
-- ============================================================
begin;
delete from public.pest_schedule_done;
delete from public.pest_schedule_rows;
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E1-sun-01','E1',1,'morning','09:00','14:00','تم تنفيذ برنامج مكافحة قوارض والمرور على جميع محطات الفخار ولا يوجد تآكل',1);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E1-sun-02','E1',1,'morning','09:00','14:00','تم تنفيذ برنامج مكافحة قوارض والمرور على جميع المحطات البلاستيكية ولا يوجد تآكل',2);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E1-sun-03','E1',1,'morning','09:00','14:00','لا يوجد تآكل في جميع المحطات البلاستيكية والفخار',3);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E1-sun-04','E1',1,'morning','09:00','14:00','تم تنفيذ برنامج مكافحة حشرات طائرة في جميع بساكت الرابش',4);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E1-sun-05','E1',1,'morning','09:00','14:00','تم تنفيذ برنامج مكافحة حشرات زاحفة في جميع المشايات حول الملاعب',5);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E1-sun-06','E1',1,'morning','09:00','14:00','تم تنفيذ برنامج مكافحة حشرات زاحفة حول منطقة المطاعم',6);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E1-sun-07','E1',1,'morning','09:00','14:00','تم تنفيذ برنامج مكافحة حشرات زاحفة في جريلات الملاعب المتعددة',7);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E1-tue-01','E1',3,'morning','09:00','14:00','تم تنفيذ برنامج مكافحة قوارض والمرور على جميع محطات الفخار ولا يوجد تآكل',1);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E1-tue-02','E1',3,'morning','09:00','14:00','تم تنفيذ برنامج مكافحة قوارض والمرور على جميع المحطات البلاستيكية ولا يوجد تآكل',2);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E1-tue-03','E1',3,'morning','09:00','14:00','لا يوجد تآكل في جميع المحطات البلاستيكية والفخار',3);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E1-tue-04','E1',3,'morning','09:00','14:00','تم تنفيذ برنامج مكافحة حشرات طائرة في جميع بساكت الرابش',4);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E1-tue-05','E1',3,'morning','09:00','14:00','تم تنفيذ برنامج مكافحة حشرات زاحفة في جميع المشايات حول الملاعب',5);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E1-tue-06','E1',3,'morning','09:00','14:00','تم تنفيذ برنامج مكافحة حشرات زاحفة حول منطقة المطاعم',6);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E1-tue-07','E1',3,'morning','09:00','14:00','تم تنفيذ برنامج مكافحة حشرات زاحفة في جريلات الملاعب المتعددة',7);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E1-wed-01','E1',4,'morning','09:00','14:00','تم تنفيذ برنامج مكافحة قوارض والمرور على جميع محطات الفخار ولا يوجد تآكل',1);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E1-wed-02','E1',4,'morning','09:00','14:00','تم تنفيذ برنامج مكافحة قوارض والمرور على جميع المحطات البلاستيكية ولا يوجد تآكل',2);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E1-wed-03','E1',4,'morning','09:00','14:00','لا يوجد تآكل في جميع المحطات البلاستيكية والفخار',3);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E1-wed-04','E1',4,'morning','09:00','14:00','تم تنفيذ برنامج مكافحة حشرات طائرة في جميع بساكت الرابش',4);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E1-wed-05','E1',4,'morning','09:00','14:00','تم تنفيذ برنامج مكافحة حشرات زاحفة في جميع المشايات حول الملاعب',5);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E1-wed-06','E1',4,'morning','09:00','14:00','تم تنفيذ برنامج مكافحة حشرات زاحفة حول منطقة المطاعم',6);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E1-wed-07','E1',4,'morning','09:00','14:00','تم تنفيذ برنامج مكافحة حشرات زاحفة في جريلات الملاعب المتعددة',7);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E2-sun-01','E2',1,'morning','09:00','14:00','تم تنفيذ برنامج مكافحة قوارض والمرور على جميع محطات الفخار ولا يوجد تآكل',1);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E2-sun-02','E2',1,'morning','09:00','14:00','تم تنفيذ برنامج مكافحة قوارض والمرور على جميع المحطات البلاستيكية ولا يوجد تآكل',2);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E2-sun-03','E2',1,'morning','09:00','14:00','لا يوجد تآكل في جميع المحطات البلاستيكية والفخار',3);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E2-sun-04','E2',1,'morning','09:00','14:00','تم تنفيذ برنامج مكافحة حشرات طائرة في جميع بساكت الرابش',4);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E2-sun-05','E2',1,'morning','09:00','14:00','تم تنفيذ برنامج مكافحة حشرات زاحفة في جميع المشايات حول الملاعب',5);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E2-sun-06','E2',1,'morning','09:00','14:00','تم تنفيذ برنامج مكافحة حشرات زاحفة حول منطقة المطاعم',6);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E2-sun-07','E2',1,'morning','09:00','14:00','تم تنفيذ برنامج مكافحة حشرات زاحفة في جريلات الملاعب المتعددة',7);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E2-tue-01','E2',3,'morning','09:00','14:00','تم تنفيذ برنامج مكافحة قوارض والمرور على جميع محطات الفخار ولا يوجد تآكل',1);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E2-tue-02','E2',3,'morning','09:00','14:00','تم تنفيذ برنامج مكافحة قوارض والمرور على جميع المحطات البلاستيكية ولا يوجد تآكل',2);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E2-tue-03','E2',3,'morning','09:00','14:00','لا يوجد تآكل في جميع المحطات البلاستيكية والفخار',3);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E2-tue-04','E2',3,'morning','09:00','14:00','تم تنفيذ برنامج مكافحة حشرات طائرة في جميع بساكت الرابش',4);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E2-tue-05','E2',3,'morning','09:00','14:00','تم تنفيذ برنامج مكافحة حشرات زاحفة في جميع المشايات حول الملاعب',5);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E2-tue-06','E2',3,'morning','09:00','14:00','تم تنفيذ برنامج مكافحة حشرات زاحفة حول منطقة المطاعم',6);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E2-tue-07','E2',3,'morning','09:00','14:00','تم تنفيذ برنامج مكافحة حشرات زاحفة في جريلات الملاعب المتعددة',7);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E2-wed-01','E2',4,'morning','09:00','14:00','تم تنفيذ برنامج مكافحة قوارض والمرور على جميع محطات الفخار ولا يوجد تآكل',1);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E2-wed-02','E2',4,'morning','09:00','14:00','تم تنفيذ برنامج مكافحة قوارض والمرور على جميع المحطات البلاستيكية ولا يوجد تآكل',2);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E2-wed-03','E2',4,'morning','09:00','14:00','لا يوجد تآكل في جميع المحطات البلاستيكية والفخار',3);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E2-wed-04','E2',4,'morning','09:00','14:00','تم تنفيذ برنامج مكافحة حشرات طائرة في جميع بساكت الرابش',4);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E2-wed-05','E2',4,'morning','09:00','14:00','تم تنفيذ برنامج مكافحة حشرات زاحفة في جميع المشايات حول الملاعب',5);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E2-wed-06','E2',4,'morning','09:00','14:00','تم تنفيذ برنامج مكافحة حشرات زاحفة حول منطقة المطاعم',6);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E2-wed-07','E2',4,'morning','09:00','14:00','تم تنفيذ برنامج مكافحة حشرات زاحفة في جريلات الملاعب المتعددة',7);
commit;

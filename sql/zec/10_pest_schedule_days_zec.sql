-- ============================================================
-- ZED East — النادي (ZEC) فقط: شغّله على مشروع Supabase بتاع النادي (مش السكني)
-- جدول المكافحة: الأحد + الثلاثاء + الجمعة (بدل الأربعاء). بيمسح الجدول القديم بالكامل (البنود + علامات التنفيذ)
-- ويضيف البنود السبعة للمرحلتين. الوقت 09:00–14:00 صباحي. ترقيم الأيام: 0=السبت 1=الأحد 3=الثلاثاء 6=الجمعة. آمن للتكرار.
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
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E1-fri-01','E1',6,'morning','09:00','14:00','تم تنفيذ برنامج مكافحة قوارض والمرور على جميع محطات الفخار ولا يوجد تآكل',1);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E1-fri-02','E1',6,'morning','09:00','14:00','تم تنفيذ برنامج مكافحة قوارض والمرور على جميع المحطات البلاستيكية ولا يوجد تآكل',2);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E1-fri-03','E1',6,'morning','09:00','14:00','لا يوجد تآكل في جميع المحطات البلاستيكية والفخار',3);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E1-fri-04','E1',6,'morning','09:00','14:00','تم تنفيذ برنامج مكافحة حشرات طائرة في جميع بساكت الرابش',4);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E1-fri-05','E1',6,'morning','09:00','14:00','تم تنفيذ برنامج مكافحة حشرات زاحفة في جميع المشايات حول الملاعب',5);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E1-fri-06','E1',6,'morning','09:00','14:00','تم تنفيذ برنامج مكافحة حشرات زاحفة حول منطقة المطاعم',6);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E1-fri-07','E1',6,'morning','09:00','14:00','تم تنفيذ برنامج مكافحة حشرات زاحفة في جريلات الملاعب المتعددة',7);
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
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E2-fri-01','E2',6,'morning','09:00','14:00','تم تنفيذ برنامج مكافحة قوارض والمرور على جميع محطات الفخار ولا يوجد تآكل',1);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E2-fri-02','E2',6,'morning','09:00','14:00','تم تنفيذ برنامج مكافحة قوارض والمرور على جميع المحطات البلاستيكية ولا يوجد تآكل',2);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E2-fri-03','E2',6,'morning','09:00','14:00','لا يوجد تآكل في جميع المحطات البلاستيكية والفخار',3);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E2-fri-04','E2',6,'morning','09:00','14:00','تم تنفيذ برنامج مكافحة حشرات طائرة في جميع بساكت الرابش',4);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E2-fri-05','E2',6,'morning','09:00','14:00','تم تنفيذ برنامج مكافحة حشرات زاحفة في جميع المشايات حول الملاعب',5);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E2-fri-06','E2',6,'morning','09:00','14:00','تم تنفيذ برنامج مكافحة حشرات زاحفة حول منطقة المطاعم',6);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('pz-E2-fri-07','E2',6,'morning','09:00','14:00','تم تنفيذ برنامج مكافحة حشرات زاحفة في جريلات الملاعب المتعددة',7);
commit;

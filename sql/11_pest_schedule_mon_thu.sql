-- ZED East (Residential فقط) — جدول مكافحة الحشرات: يمسح القديم كله ويحط برنامج الاثنين والخميس
-- الاثنين 09:00–14:00 | الخميس يبدأ 07:00 (عشان الـ Fogger بدري) — لكل المرحلتين E1 و E2، الشيفت الصباحي
-- مفيش توقيت لكل مهمة: كل البنود بنفس نافذة اليوم.
begin;
delete from public.pest_schedule_done;
delete from public.pest_schedule_rows;
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('ps-e1-mon-01','E1',2,'morning','09:00','14:00','المرور على محطات الطعوم السامة: فحص التآكل، واستبدال الطعوم التالفة والمتآكلة بأخرى جديدة، وتوزيع طعوم جديدة على المحطات الفارغة. وتسجيل المحطات المكسورة والمفقودة لتوزيع محطات جديدة في الزيارة القادمة',0);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('ps-e1-mon-02','E1',2,'morning','09:00','14:00','المرور على المصائد الفرمونية: متابعة الكثافة، واستبدال المصائد التالفة بأخرى جديدة',1);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('ps-e1-mon-03','E1',2,'morning','09:00','14:00','فحص النمل والصراصير في الممرات والشوارع (تسجيل أي مظهر إصابة)',2);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('ps-e1-mon-04','E1',2,'morning','09:00','14:00','البحث عن وجود حيوانات ضالة في الموقع',3);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('ps-e1-mon-05','E1',2,'morning','09:00','14:00','رش زيوت طبيعية عند عمارة db-c3 لتقليل نشاط الناموس',4);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('ps-e1-mon-06','E1',2,'morning','09:00','14:00','رش العمائر بالكامل من الداخل',5);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('ps-e1-thu-01','E1',5,'morning','07:00','14:00','رش Fogger (ضباب) — لازم يتنفذ بدري',0);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('ps-e1-thu-02','E1',5,'morning','07:00','14:00','المرور على محطات الطعوم السامة: فحص التآكل، واستبدال الطعوم التالفة والمتآكلة بأخرى جديدة، وتوزيع طعوم جديدة على المحطات الفارغة. وتسجيل المحطات المكسورة والمفقودة لتوزيع محطات جديدة في الزيارة القادمة',1);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('ps-e1-thu-03','E1',5,'morning','07:00','14:00','المرور على المصائد الفرمونية: متابعة الكثافة، واستبدال المصائد التالفة بأخرى جديدة',2);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('ps-e1-thu-04','E1',5,'morning','07:00','14:00','فحص النمل والصراصير في الممرات والشوارع (تسجيل أي مظهر إصابة)',3);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('ps-e1-thu-05','E1',5,'morning','07:00','14:00','البحث عن وجود حيوانات ضالة في الموقع',4);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('ps-e1-thu-06','E1',5,'morning','07:00','14:00','رش زيوت طبيعية عند عمارة db-c3 لتقليل نشاط الناموس',5);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('ps-e1-thu-07','E1',5,'morning','07:00','14:00','رش العمائر بالكامل من الداخل',6);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('ps-e2-mon-01','E2',2,'morning','09:00','14:00','المرور على محطات الطعوم السامة: فحص التآكل، واستبدال الطعوم التالفة والمتآكلة بأخرى جديدة، وتوزيع طعوم جديدة على المحطات الفارغة. وتسجيل المحطات المكسورة والمفقودة لتوزيع محطات جديدة في الزيارة القادمة',0);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('ps-e2-mon-02','E2',2,'morning','09:00','14:00','المرور على المصائد الفرمونية: متابعة الكثافة، واستبدال المصائد التالفة بأخرى جديدة',1);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('ps-e2-mon-03','E2',2,'morning','09:00','14:00','فحص النمل والصراصير في الممرات والشوارع (تسجيل أي مظهر إصابة)',2);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('ps-e2-mon-04','E2',2,'morning','09:00','14:00','البحث عن وجود حيوانات ضالة في الموقع',3);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('ps-e2-mon-05','E2',2,'morning','09:00','14:00','رش زيوت طبيعية عند عمارة db-c3 لتقليل نشاط الناموس',4);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('ps-e2-mon-06','E2',2,'morning','09:00','14:00','رش العمائر بالكامل من الداخل',5);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('ps-e2-thu-01','E2',5,'morning','07:00','14:00','رش Fogger (ضباب) — لازم يتنفذ بدري',0);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('ps-e2-thu-02','E2',5,'morning','07:00','14:00','المرور على محطات الطعوم السامة: فحص التآكل، واستبدال الطعوم التالفة والمتآكلة بأخرى جديدة، وتوزيع طعوم جديدة على المحطات الفارغة. وتسجيل المحطات المكسورة والمفقودة لتوزيع محطات جديدة في الزيارة القادمة',1);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('ps-e2-thu-03','E2',5,'morning','07:00','14:00','المرور على المصائد الفرمونية: متابعة الكثافة، واستبدال المصائد التالفة بأخرى جديدة',2);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('ps-e2-thu-04','E2',5,'morning','07:00','14:00','فحص النمل والصراصير في الممرات والشوارع (تسجيل أي مظهر إصابة)',3);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('ps-e2-thu-05','E2',5,'morning','07:00','14:00','البحث عن وجود حيوانات ضالة في الموقع',4);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('ps-e2-thu-06','E2',5,'morning','07:00','14:00','رش زيوت طبيعية عند عمارة db-c3 لتقليل نشاط الناموس',5);
insert into public.pest_schedule_rows(id,phase,weekday,shift,start_time,end_time,task,position) values ('ps-e2-thu-07','E2',5,'morning','07:00','14:00','رش العمائر بالكامل من الداخل',6);
commit;

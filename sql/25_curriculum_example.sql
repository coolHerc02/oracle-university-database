-- Committed fictional seed, NOT a rollback-only demonstration.
-- Run only during installation in a separate session with no pending work.
set define off
set serveroutput on
whenever sqlerror exit sql.sqlcode rollback
declare
 sit number;kst number;sa number;math number;cs number;ck number;cm number;n number;
 items university_api.t_curriculum_list;ids sys.odcinumberlist;g university_api.t_grade_list;
 procedure queue(sp number,d number,sem number) is x number;
 begin
  select count(*) into x from curriculum where specialty_id=sp and discipline_id=d;
  if x=0 then
   x:=items.count+1;items(x).specialty_id:=sp;items(x).discipline_id:=d;
   items(x).semester_no:=sem;items(x).teacher_id:=1;items(x).academic_year:=2026;
  end if;
 end;
begin
 select min(specialty_id) into sit from specialties where specialty_name=unistr('\0421\0418\0422');
 if sit is null then insert into specialties(specialty_name) values(unistr('\0421\0418\0422')) returning specialty_id into sit;end if;
 select min(specialty_id) into kst from specialties where specialty_name=unistr('\041a\0421\0422');
 if kst is null then insert into specialties(specialty_name) values(unistr('\041a\0421\0422')) returning specialty_id into kst;end if;
 select min(discipline_id) into sa from disciplines where discipline_name=unistr('\0421\0410');
 if sa is null then university_api.create_catalog_discipline(unistr('\0421\0410'),sa);end if;
 select discipline_id into math from disciplines where discipline_name=unistr('\041c\0430\0442\0435\043c\0430\0442\0438\043a\0430');
 queue(sit,sa,6);queue(kst,sa,4);queue(sit,math,1);queue(kst,math,1);
 if items.count>0 then university_api.add_curricula(items,ids);end if;
 select curriculum_id into cs from curriculum where specialty_id=sit and discipline_id=sa;
 select curriculum_id into ck from curriculum where specialty_id=kst and discipline_id=sa;
 select curriculum_id into cm from curriculum where specialty_id=kst and discipline_id=math;
 select count(*) into n from discipline_teachers where teacher_id=2 and academic_year=2026 and curriculum_id in(ck,cm);
 if n=0 then university_api.assign_teacher_year(2,2026,sys.odcinumberlist(ck,cm));
 elsif n=1 then
  for r in(select column_value curriculum_id from table(sys.odcinumberlist(ck,cm)) x
   where not exists(select 1 from discipline_teachers dt where dt.curriculum_id=x.column_value and dt.teacher_id=2 and dt.academic_year=2026)) loop
   university_api.assign_curriculum_teacher(r.curriculum_id,2,2026);
  end loop;
 end if;
 g(1).discipline_id:=sa;g(1).grade_value:=5;g(1).grade_date:=date '2026-10-20';g(1).teacher_id:=1;g(1).academic_year:=2026;
 g(2).discipline_id:=math;g(2).grade_value:=6;g(2).grade_date:=date '2026-10-20';g(2).teacher_id:=1;g(2).academic_year:=2026;
 select count(*) into n from students where faculty_number='SIT-DEMO';
 if n=0 then university_api.create_student('SIT-DEMO','Demo',null,'SIT',sit,3,'sit.demo@university.example',g);end if;
 select count(*) into n from students where faculty_number='KST-DEMO';
 if n=0 then university_api.create_student('KST-DEMO','Demo',null,'KST',kst,2,'kst.demo@university.example',g);end if;
 university_api.validate_rules;
end;
/
commit;
select sp.specialty_name,d.discipline_name,c.semester_no,t.email teacher_email,
 to_char(dt.academic_year,'FM0000')||'/'||to_char(dt.academic_year+1,'FM0000') academic_year_label
from curriculum c join specialties sp on sp.specialty_id=c.specialty_id
join disciplines d on d.discipline_id=c.discipline_id join discipline_teachers dt on dt.curriculum_id=c.curriculum_id
join teachers t on t.teacher_id=dt.teacher_id
where sp.specialty_name in(unistr('\0421\0418\0422'),unistr('\041a\0421\0422'))
order by sp.specialty_name,d.discipline_name,dt.academic_year,t.email;
prompt CURRICULUM_EXAMPLE_READY

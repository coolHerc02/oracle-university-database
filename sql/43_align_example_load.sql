-- Approved fictional-data correction: teacher 2 also teaches KST Mathematics in 2026/2027.
-- Does not commit. The installer 41 commits its own isolated-session update.
set define off
set serveroutput on
whenever sqlerror continue none
declare c number;n number;
begin
 savepoint example_load_alignment;
 select c.curriculum_id into c from curriculum c join specialties s on s.specialty_id=c.specialty_id
 join disciplines d on d.discipline_id=c.discipline_id
 where s.specialty_name=unistr('\041a\0421\0422')
 and d.discipline_name=unistr('\041c\0430\0442\0435\043c\0430\0442\0438\043a\0430');
 select count(*) into n from discipline_teachers where curriculum_id=c and teacher_id=2 and academic_year=2026;
 if n=0 then university_api.assign_curriculum_teacher(c,2,2026);end if;
 university_api.validate_rules;
 dbms_output.put_line('APPROVED_EXAMPLE_LOAD_ALIGNED');
exception when others then rollback to example_load_alignment;raise;
end;
/

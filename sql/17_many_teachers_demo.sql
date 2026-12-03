-- Caller-safe demonstration: only its own savepoint is rolled back.
set define off
set serveroutput on size unlimited
whenever sqlerror continue none
declare c number;t number;
begin
 savepoint shared_teacher_demo;
 select c.curriculum_id into c from curriculum c join specialties s on s.specialty_id=c.specialty_id
 join disciplines d on d.discipline_id=c.discipline_id
 where s.specialty_name=unistr('\041a\043e\043c\043f\044e\0442\044a\0440\043d\0438 \043d\0430\0443\043a\0438')
 and d.discipline_name=unistr('\041c\0430\0442\0435\043c\0430\0442\0438\043a\0430');
 select teacher_id into t from teachers where email='teacher6@university.example';
 discipline_teacher_ins(c,t,2025);
 for r in(select discipline_name,teacher_count,grade_value,average_grade
  from v_academic_report where faculty_number='00010001' order by semester_no,discipline_name) loop
  dbms_output.put_line(r.discipline_name||' | teachers='||r.teacher_count||' | grade='||r.grade_value||' | average='||r.average_grade);
 end loop;
 discipline_teacher_del(c,t,2025);
 rollback to shared_teacher_demo;
 dbms_output.put_line('MANY_TEACHERS_DEMO_ROLLED_BACK');
exception when others then rollback to shared_teacher_demo;raise;
end;
/

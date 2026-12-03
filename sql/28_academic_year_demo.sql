-- New academic year is assigned atomically to TWO distinct disciplines.
set define off
set serveroutput on size unlimited
whenever sqlerror continue none
declare courses sys.odcinumberlist;t number;
begin
 savepoint year_demo;
 select teacher_id into t from teachers where email='teacher4@university.example';
 select c.curriculum_id bulk collect into courses from curriculum c
 join specialties s on s.specialty_id=c.specialty_id join disciplines d on d.discipline_id=c.discipline_id
 join discipline_teachers dt on dt.curriculum_id=c.curriculum_id join teachers original on original.teacher_id=dt.teacher_id
 where original.email='teacher3@university.example' and dt.academic_year=2025
 and s.specialty_name=unistr('\041a\043e\043c\043f\044e\0442\044a\0440\043d\0438 \043d\0430\0443\043a\0438')
 order by d.discipline_name;
 university_api.assign_teacher_year(t,2030,courses);
 for r in(select d.discipline_name,s.specialty_name,c.semester_no,t.email,dt.academic_year
  from discipline_teachers dt join curriculum c on c.curriculum_id=dt.curriculum_id
  join disciplines d on d.discipline_id=c.discipline_id join specialties s on s.specialty_id=c.specialty_id
  join teachers t on t.teacher_id=dt.teacher_id
  where t.email='teacher4@university.example' and dt.academic_year=2030
  order by s.specialty_name,c.semester_no,d.discipline_name) loop
  dbms_output.put_line(r.discipline_name||' | '||r.specialty_name||' | semester='||r.semester_no||' | '||r.email||' | '||r.academic_year||'/'||(r.academic_year+1));
 end loop;
 academic_report('00010001');
 rollback to year_demo;
 dbms_output.put_line('ACADEMIC_YEAR_DEMO_ROLLED_BACK');
exception when others then rollback to year_demo;raise;
end;
/

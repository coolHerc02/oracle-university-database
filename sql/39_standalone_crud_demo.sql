-- F5 as UNIVERSITY_PROJECT. No DDL, COMMIT or global ROLLBACK.
set define off
set serveroutput on size unlimited
whenever sqlerror continue none
declare sp number;title_key number;year_no number;sem number;
begin
 savepoint standalone_demo;
 specialty_ins('DEMO procedure specialty',sp);
 list_specialties('DEMO procedure');
 specialty_upd(sp,'DEMO procedure specialty updated');
 list_specialties('DEMO procedure');
 specialty_del(sp);
 academic_title_ins('DEMO procedure title',title_key);
 list_academic_titles('DEMO procedure');
 academic_title_upd(title_key,'DEMO procedure title updated');
 academic_title_del(title_key);
 select max(study_year_no)+1 into year_no from study_years;
 study_year_ins(year_no,'DEMO procedure year');
 list_study_years('DEMO procedure');
 study_year_upd(year_no,'DEMO procedure year updated');
 sem:=2*(year_no-1)+1;
 semester_ins(sem,year_no,1);
 list_semesters('DEMO procedure');
 semester_upd(sem,year_no,1);
 semester_del(sem);
 study_year_del(year_no);
 -- All legal grade values are occupied. Its full C/U/D demonstration is
 -- in 38: references are temporarily moved and all rows restored by savepoint.
 list_grade_scale;
 list_students;list_teachers;list_disciplines;list_curriculum;
 list_teaching_assignments;list_grades;
 rollback to standalone_demo;
 dbms_output.put_line('STANDALONE_CRUD_DEMO_ROLLED_BACK');
exception when others then rollback to standalone_demo;raise;
end;
/

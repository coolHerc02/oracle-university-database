-- Install in a separate session after finishing any pending transaction.
-- Oracle DDL commits implicitly. These procedures themselves never COMMIT.
-- ID parameters are internal write keys, not report output/search filters.
set define off
set serveroutput on
whenever sqlerror exit sql.sqlcode rollback
begin
 if user<>'UNIVERSITY_PROJECT' then raise_application_error(-20000,'Use UNIVERSITY_PROJECT.');end if;
end;
/

create or replace procedure specialty_ins(p_name specialties.specialty_name%type,p_key out specialties.specialty_id%type) authid definer as
begin
 insert into specialties(specialty_name) values(p_name) returning specialty_id into p_key;
end;
/
create or replace procedure specialty_upd(p_key specialties.specialty_id%type,p_name specialties.specialty_name%type) authid definer as
begin
 update specialties set specialty_name=p_name where specialty_id=p_key;
 if sql%rowcount<>1 then raise_application_error(-20080,'SPECIALTIES row not found.');end if;
end;
/
create or replace procedure specialty_del(p_key specialties.specialty_id%type) authid definer as
begin
 delete from specialties where specialty_id=p_key;
 if sql%rowcount<>1 then raise_application_error(-20080,'SPECIALTIES row not found.');end if;
end;
/

create or replace procedure academic_title_ins(p_name academic_titles.title_name%type,p_key out academic_titles.title_id%type) authid definer as
begin
 insert into academic_titles(title_name) values(p_name) returning title_id into p_key;
end;
/
create or replace procedure academic_title_upd(p_key academic_titles.title_id%type,p_name academic_titles.title_name%type) authid definer as
begin
 update academic_titles set title_name=p_name where title_id=p_key;
 if sql%rowcount<>1 then raise_application_error(-20080,'ACADEMIC_TITLES row not found.');end if;
end;
/
create or replace procedure academic_title_del(p_key academic_titles.title_id%type) authid definer as
begin
 delete from academic_titles where title_id=p_key;
 if sql%rowcount<>1 then raise_application_error(-20080,'ACADEMIC_TITLES row not found.');end if;
end;
/

create or replace procedure study_year_ins(p_key study_years.study_year_no%type,p_label study_years.year_label%type) authid definer as
begin
 insert into study_years(study_year_no,year_label) values(p_key,p_label);
end;
/
create or replace procedure study_year_upd(p_key study_years.study_year_no%type,p_label study_years.year_label%type) authid definer as
begin
 update study_years set year_label=p_label where study_year_no=p_key;
 if sql%rowcount<>1 then raise_application_error(-20080,'STUDY_YEARS row not found.');end if;
end;
/
create or replace procedure study_year_del(p_key study_years.study_year_no%type) authid definer as
begin
 delete from study_years where study_year_no=p_key;
 if sql%rowcount<>1 then raise_application_error(-20080,'STUDY_YEARS row not found.');end if;
end;
/

create or replace procedure semester_ins(p_key semesters.semester_no%type,p_year semesters.study_year_no%type,p_term semesters.term_no%type) authid definer as
begin
 insert into semesters(semester_no,study_year_no,term_no) values(p_key,p_year,p_term);
end;
/
create or replace procedure semester_upd(p_key semesters.semester_no%type,p_year semesters.study_year_no%type,p_term semesters.term_no%type,p_new_key semesters.semester_no%type default null) authid definer as
begin
 update semesters set study_year_no=p_year,term_no=p_term,semester_no=nvl(p_new_key,p_key) where semester_no=p_key;
 if sql%rowcount<>1 then raise_application_error(-20080,'SEMESTERS row not found.');end if;
end;
/
create or replace procedure semester_del(p_key semesters.semester_no%type) authid definer as
begin
 delete from semesters where semester_no=p_key;
 if sql%rowcount<>1 then raise_application_error(-20080,'SEMESTERS row not found.');end if;
end;
/

create or replace procedure grade_scale_ins(p_key grade_scale.grade_value%type,p_label grade_scale.grade_label%type,p_passing grade_scale.is_passing%type) authid definer as
begin
 insert into grade_scale(grade_value,grade_label,is_passing) values(p_key,p_label,p_passing);
end;
/
create or replace procedure grade_scale_upd(p_key grade_scale.grade_value%type,p_label grade_scale.grade_label%type,p_passing grade_scale.is_passing%type) authid definer as
begin
 update grade_scale set grade_label=p_label,is_passing=p_passing where grade_value=p_key;
 if sql%rowcount<>1 then raise_application_error(-20080,'GRADE_SCALE row not found.');end if;
end;
/
create or replace procedure grade_scale_del(p_key grade_scale.grade_value%type) authid definer as
begin
 delete from grade_scale where grade_value=p_key;
 if sql%rowcount<>1 then raise_application_error(-20080,'GRADE_SCALE row not found.');end if;
end;
/

create or replace procedure student_del(p_number students.faculty_number%type) authid definer as
begin
 university_api.delete_student(p_number);
end;
/

create or replace procedure teacher_del(p_teacher teachers.teacher_id%type) authid definer as
begin
 university_api.delete_teacher(p_teacher);
end;
/

create or replace procedure discipline_del(p_discipline disciplines.discipline_id%type) authid definer as
begin
 university_api.delete_discipline(p_discipline);
end;
/

create or replace procedure grade_del(p_number grades.faculty_number%type,p_discipline disciplines.discipline_id%type,p_academic_year number default null) authid definer as
begin
 university_api.delete_grade(p_number,p_discipline,p_academic_year);
end;
/

create or replace procedure curriculum_ins(p_specialty curriculum.specialty_id%type,p_discipline curriculum.discipline_id%type,p_semester curriculum.semester_no%type,p_teacher teachers.teacher_id%type,p_id out curriculum.curriculum_id%type,p_academic_year number default null) authid definer as
begin
 university_api.add_curriculum(p_specialty,p_discipline,p_semester,p_teacher,p_id,p_academic_year);
end;
/

create or replace procedure curriculum_upd(p_id curriculum.curriculum_id%type,p_semester curriculum.semester_no%type) authid definer as
begin
 university_api.update_curriculum(p_id,p_semester);
end;
/

create or replace procedure curriculum_del(p_id curriculum.curriculum_id%type) authid definer as
begin
 university_api.delete_curriculum(p_id);
end;
/

create or replace procedure discipline_teacher_upd(p_curriculum discipline_teachers.curriculum_id%type,p_old_teacher teachers.teacher_id%type,p_new_teacher teachers.teacher_id%type,p_academic_year number default null) authid definer as
begin
 university_api.replace_curriculum_teacher(p_curriculum,p_old_teacher,p_new_teacher,p_academic_year);
end;
/

create or replace procedure teacher_curricula_ins(p_first teachers.first_name%type,p_middle teachers.middle_name%type,p_last teachers.last_name%type,p_title teachers.title_id%type,p_phone teachers.phone%type,p_email teachers.email%type,p_curricula sys.odcinumberlist,p_academic_year number,p_teacher out teachers.teacher_id%type) authid definer as
begin
 university_api.create_teacher_for_curricula(p_first,p_middle,p_last,p_title,p_phone,p_email,p_curricula,p_academic_year,p_teacher);
end;
/

begin
 dbms_utility.compile_schema(schema=>user,compile_all=>false);
 for e in(select name,line,text from user_errors order by name,sequence) loop
  dbms_output.put_line(e.name||':'||e.line||' '||e.text);
 end loop;
end;
/
declare n number;
begin
 select count(*) into n from user_objects where status<>'VALID';
 if n<>0 then raise_application_error(-20050,'Invalid CRUD objects.');end if;
 dbms_output.put_line('STANDALONE_CRUD_COMPILED: 24 added procedures; 49 standalone procedures in total');
end;
/

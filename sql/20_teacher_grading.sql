-- Narrow, definer-rights API. Grant only this package to teacher database users.
-- A teacher login is UP_TEACHER_<teacher_id>; SESSION_USER cannot be selected
-- by supplying an API parameter or changing CURRENT_SCHEMA/CLIENT_IDENTIFIER.
set define off
set serveroutput on
whenever sqlerror exit sql.sqlcode rollback
create or replace package teacher_grading authid definer as
    function current_teacher_id return number;
    procedure insert_grade(p_student varchar2,p_discipline number,p_grade number,p_date date,p_academic_year number default null);
    procedure update_grade(p_student varchar2,p_discipline number,p_grade number,p_date date,p_academic_year number default null);
    procedure delete_grade(p_student varchar2,p_discipline number,p_academic_year number default null);
    procedure read_grades(p_result out sys_refcursor,p_academic_year number default null);
end teacher_grading;
/
create or replace package body teacher_grading as
    function current_teacher_id return number is t number;
    begin
        select min(teacher_id) into t from teachers
        where sys_context('USERENV','SESSION_USER')='UP_TEACHER_'||to_char(teacher_id,'TM9');
        if t is null then raise_application_error(-20100,'No teacher mapped to this authenticated Oracle login.'); end if;
        return t;
    end;
    function assigned_teacher(p_student varchar2,p_discipline number,p_year number default null) return number is t number;n number;
    begin
        t:=current_teacher_id;
        select count(*) into n from discipline_teachers where curriculum_id=university_api.curriculum_for(p_student,p_discipline) and teacher_id=t and academic_year=university_api.grade_year(p_student,university_api.curriculum_for(p_student,p_discipline),p_year,t);
        if n<>1 then raise_application_error(-20102,'This teacher does not teach this discipline.'); end if;
        return t;
    end;
    procedure require_own_grade(p_student varchar2,p_discipline number,p_teacher number) is author number;
    begin
      select teacher_id into author from grades where faculty_number=p_student and curriculum_id=university_api.curriculum_for(p_student,p_discipline);
      if author<>p_teacher then raise_application_error(-20176,'Only the original grading teacher may update or delete this grade.');end if;
    exception when no_data_found then raise_application_error(-20062,'Grade does not exist.');
    end;
    procedure insert_grade(p_student varchar2,p_discipline number,p_grade number,p_date date,p_academic_year number default null) is t number;n number;
    begin
        savepoint teacher_grade_change;
        lock table students,teachers,disciplines,curriculum,discipline_teachers,grades in exclusive mode nowait;
        t:=assigned_teacher(p_student,p_discipline,p_academic_year);
        select count(*) into n from grades where faculty_number=p_student and curriculum_id=university_api.curriculum_for(p_student,p_discipline);
        if n<>0 then raise_application_error(-20061,'Grade already exists; use UPDATE_GRADE.'); end if;
        university_api.set_grade(p_student,p_discipline,p_grade,p_date,t,p_academic_year);
    exception when others then rollback to teacher_grade_change;raise;
    end;
    procedure update_grade(p_student varchar2,p_discipline number,p_grade number,p_date date,p_academic_year number default null) is t number;n number;
    begin
        savepoint teacher_grade_change;
        lock table students,teachers,disciplines,curriculum,discipline_teachers,grades in exclusive mode nowait;
        t:=assigned_teacher(p_student,p_discipline,p_academic_year);
        select count(*) into n from grades where faculty_number=p_student and curriculum_id=university_api.curriculum_for(p_student,p_discipline);
        if n<>1 then raise_application_error(-20062,'Grade does not exist; use INSERT_GRADE.'); end if;
        require_own_grade(p_student,p_discipline,t);
        university_api.set_grade(p_student,p_discipline,p_grade,p_date,t,p_academic_year);
    exception when others then rollback to teacher_grade_change;raise;
    end;
    procedure delete_grade(p_student varchar2,p_discipline number,p_academic_year number default null) is t number;
    begin
        savepoint teacher_grade_change;
        lock table students,teachers,disciplines,curriculum,discipline_teachers,grades in exclusive mode nowait;
        t:=assigned_teacher(p_student,p_discipline,p_academic_year);
        require_own_grade(p_student,p_discipline,t);
        university_api.delete_grade(p_student,p_discipline,p_academic_year);
    exception when others then rollback to teacher_grade_change;raise;
    end;
    procedure read_grades(p_result out sys_refcursor,p_academic_year number default null) is t number;
    begin
        t:=current_teacher_id;
        open p_result for select r.faculty_number,r.student_name,r.student_email,r.specialty_name,r.study_year_no,r.year_label,
          r.discipline_name,r.semester_no,r.teacher_count,r.teacher_name,r.academic_title,r.teacher_phone,r.teacher_email,
          r.grade_value,r.grade_label,r.grade_date,r.is_passing,r.academic_year,r.academic_year_label,
          r.grading_teacher_name,r.grading_teacher_title,r.grading_teacher_phone,r.grading_teacher_email,r.average_grade from v_academic_report r
        join discipline_teachers permission on permission.curriculum_id=r.curriculum_id and permission.teacher_id=t and permission.academic_year=r.academic_year
        where (p_academic_year is null or r.academic_year=p_academic_year)
        order by r.faculty_number,r.semester_no,r.discipline_name,r.discipline_id;
    end;
end teacher_grading;
/
declare n number;
begin
 select count(*) into n from user_errors;
 if n<>0 then raise_application_error(-20109,'Compilation errors exist.');end if;
 dbms_output.put_line('TEACHER_GRADING_COMPILED');
end;
/

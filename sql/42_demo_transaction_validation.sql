-- Generated transaction regression: run in a separate verification session.
-- Intentional ORA-20399 errors test each demo's failure cleanup.
-- No DDL, COMMIT or global ROLLBACK. Earlier caller work is preserved.
set define off
set serveroutput on size unlimited
whenever sqlerror continue none
variable tx_previous_label varchar2(4000)
savepoint transaction_suite_start;


prompt TRANSACTION_CASE|04_data_corrections.sql|success
savepoint transaction_case_start;
begin
 select year_label into :tx_previous_label from study_years where study_year_no=1;
 update study_years set year_label='TX_CHECK_1' where study_year_no=1;
end;
/

set define off
whenever sqlerror continue none
set long 1000000
set longchunksize 32767
set serveroutput on
set linesize 420
set pagesize 100
set trimout on
set trimspool on
alter session set nls_date_format='YYYY-MM-DD';
column student_name format a35
column specialty_name format a32
column year_label format a10
column discipline_name format a30
column teacher_name format a35
column academic_title format a18
column title_name format a18
column student_email format a30
column teacher_email format a30
column teacher_phone format a18
column faculty_number format a22
column email format a40
column grade_label format a14
column average_grade format 990.00
column rank_position format 999

-- Demonstrates input/correction. The examples are rolled back deliberately.
-- Remove the final rollback and COMMIT explicitly to retain your own corrections.
savepoint demonstration_start;
declare
 l_id number;
 l_grades university_api.t_grade_list;
begin
 select min(discipline_id) into l_id from disciplines where discipline_name=unistr('\041c\0430\0442\0435\043c\0430\0442\0438\043a\0430');
 university_api.set_grade('00010001',l_id,5,date '2026-06-15');
 university_api.update_student('00010001',unistr('\0410\043b\0435\043a\0441\0430\043d\0434\044a\0440'),unistr('\0418\0432\0430\043d\043e\0432'),unistr('\041f\0435\0442\0440\043e\0432'),
                               1,1,'alexander.petrov@university.example');
 university_api.rename_student_number('00010001','DEMO-00010001');
 university_api.print_academic_report('DEMO-00010001');

 l_grades(1).teacher_id:=1;l_grades(2).teacher_id:=1;
 l_grades(1).academic_year:=2025;l_grades(2).academic_year:=2025;
 l_grades(1).discipline_id := l_id; l_grades(1).grade_value := 4;
 l_grades(1).grade_date := date '2026-06-15';
 select min(discipline_id) into l_grades(2).discipline_id from disciplines
 where discipline_name=unistr('\0410\043b\0433\043e\0440\0438\0442\043c\0438');
 l_grades(2).grade_value := 5; l_grades(2).grade_date := date '2026-06-16';
 university_api.create_student('DEMO-NEW',unistr('\0414\0435\043c\043e'),null,unistr('\0421\0442\0443\0434\0435\043d\0442'),1,1,
                               'demo@university.example',l_grades);
exception when others then rollback to demonstration_start;raise;
end;
/
select faculty_number,student_name,student_email email from v_student_averages
where faculty_number in ('DEMO-00010001','DEMO-NEW') order by faculty_number;
rollback to demonstration_start;
exec university_api.validate_rules;
prompt CORRECTION_DEMONSTRATION_ROLLED_BACK_OK


declare n number;l_label study_years.year_label%type;
begin
 select count(*) into n from study_years where study_year_no=1 and year_label='TX_CHECK_1';
 if n<>1 then raise_application_error(-20398,'Demo lost earlier pending work: 04_data_corrections.sql/success');end if;
 dbms_output.put_line('TX_PASS|04_data_corrections.sql|success|earlier_pending_work_kept');
 rollback to transaction_case_start;
 select year_label into l_label from study_years where study_year_no=1;
 if l_label<>:tx_previous_label then raise_application_error(-20398,'Demo committed the caller transaction: 04_data_corrections.sql/success');end if;
 dbms_output.put_line('TX_PASS|04_data_corrections.sql|success|not_committed_and_restored');
exception when others then rollback to transaction_suite_start;raise;
end;
/


prompt TRANSACTION_CASE|04_data_corrections.sql|injected_failure
savepoint transaction_case_start;
begin
 select year_label into :tx_previous_label from study_years where study_year_no=1;
 update study_years set year_label='TX_CHECK_2' where study_year_no=1;
end;
/

set define off
whenever sqlerror continue none
set long 1000000
set longchunksize 32767
set serveroutput on
set linesize 420
set pagesize 100
set trimout on
set trimspool on
alter session set nls_date_format='YYYY-MM-DD';
column student_name format a35
column specialty_name format a32
column year_label format a10
column discipline_name format a30
column teacher_name format a35
column academic_title format a18
column title_name format a18
column student_email format a30
column teacher_email format a30
column teacher_phone format a18
column faculty_number format a22
column email format a40
column grade_label format a14
column average_grade format 990.00
column rank_position format 999

-- Demonstrates input/correction. The examples are rolled back deliberately.
-- Remove the final rollback and COMMIT explicitly to retain your own corrections.
savepoint demonstration_start;
declare
 l_id number;
 l_grades university_api.t_grade_list;
begin

 raise_application_error(-20399,'Injected demo failure');
 select min(discipline_id) into l_id from disciplines where discipline_name=unistr('\041c\0430\0442\0435\043c\0430\0442\0438\043a\0430');
 university_api.set_grade('00010001',l_id,5,date '2026-06-15');
 university_api.update_student('00010001',unistr('\0410\043b\0435\043a\0441\0430\043d\0434\044a\0440'),unistr('\0418\0432\0430\043d\043e\0432'),unistr('\041f\0435\0442\0440\043e\0432'),
                               1,1,'alexander.petrov@university.example');
 university_api.rename_student_number('00010001','DEMO-00010001');
 university_api.print_academic_report('DEMO-00010001');

 l_grades(1).teacher_id:=1;l_grades(2).teacher_id:=1;
 l_grades(1).academic_year:=2025;l_grades(2).academic_year:=2025;
 l_grades(1).discipline_id := l_id; l_grades(1).grade_value := 4;
 l_grades(1).grade_date := date '2026-06-15';
 select min(discipline_id) into l_grades(2).discipline_id from disciplines
 where discipline_name=unistr('\0410\043b\0433\043e\0440\0438\0442\043c\0438');
 l_grades(2).grade_value := 5; l_grades(2).grade_date := date '2026-06-16';
 university_api.create_student('DEMO-NEW',unistr('\0414\0435\043c\043e'),null,unistr('\0421\0442\0443\0434\0435\043d\0442'),1,1,
                               'demo@university.example',l_grades);
exception when others then rollback to demonstration_start;raise;
end;
/
select faculty_number,student_name,student_email email from v_student_averages
where faculty_number in ('DEMO-00010001','DEMO-NEW') order by faculty_number;
rollback to demonstration_start;
exec university_api.validate_rules;
prompt CORRECTION_DEMONSTRATION_ROLLED_BACK_OK


declare n number;l_label study_years.year_label%type;
begin
 select count(*) into n from study_years where study_year_no=1 and year_label='TX_CHECK_2';
 if n<>1 then raise_application_error(-20398,'Demo lost earlier pending work: 04_data_corrections.sql/injected_failure');end if;
 dbms_output.put_line('TX_PASS|04_data_corrections.sql|injected_failure|earlier_pending_work_kept');
 rollback to transaction_case_start;
 select year_label into l_label from study_years where study_year_no=1;
 if l_label<>:tx_previous_label then raise_application_error(-20398,'Demo committed the caller transaction: 04_data_corrections.sql/injected_failure');end if;
 dbms_output.put_line('TX_PASS|04_data_corrections.sql|injected_failure|not_committed_and_restored');
exception when others then rollback to transaction_suite_start;raise;
end;
/


prompt TRANSACTION_CASE|05_search.sql|success
savepoint transaction_case_start;
begin
 select year_label into :tx_previous_label from study_years where study_year_no=1;
 update study_years set year_label='TX_CHECK_3' where study_year_no=1;
end;
/

set define off
whenever sqlerror continue none
set long 1000000
set longchunksize 32767
set serveroutput on
set linesize 420
set pagesize 100
set trimout on
set trimspool on
alter session set nls_date_format='YYYY-MM-DD';
column student_name format a35
column specialty_name format a32
column year_label format a10
column discipline_name format a30
column teacher_name format a35
column academic_title format a18
column title_name format a18
column student_email format a30
column teacher_email format a30
column teacher_phone format a18
column faculty_number format a12
column grade_label format a14
column average_grade format 990.00
column rank_position format 999

-- Change the bound parameter to search for another student.
variable p_faculty_number varchar2(20)
exec :p_faculty_number := '00010001';
prompt SEARCH_1_GRADES_BY_STUDENT
select faculty_number,student_name,student_email,specialty_name,year_label,
       discipline_name,semester_no,academic_year_label,grade_value,grade_label,grade_date,
       grading_teacher_name,grading_teacher_title,grading_teacher_phone,grading_teacher_email
from v_academic_report where faculty_number = :p_faculty_number
order by semester_no,discipline_name,academic_year_label;

-- User-facing filters use meaningful names, not surrogate IDs.
variable p_discipline_name varchar2(100)
exec :p_discipline_name := unistr('\0411\0430\0437\0438 \043e\0442 \0434\0430\043d\043d\0438');
prompt SEARCH_2_GRADES_BY_DISCIPLINE
select discipline_name,faculty_number,student_name,student_email,specialty_name,year_label,
       semester_no,academic_year_label,grade_value,grade_label,grade_date,
       grading_teacher_name,grading_teacher_title,grading_teacher_phone,grading_teacher_email
from v_academic_report where discipline_name = :p_discipline_name
order by student_name,faculty_number,academic_year_label;


declare n number;l_label study_years.year_label%type;
begin
 select count(*) into n from study_years where study_year_no=1 and year_label='TX_CHECK_3';
 if n<>1 then raise_application_error(-20398,'Demo lost earlier pending work: 05_search.sql/success');end if;
 dbms_output.put_line('TX_PASS|05_search.sql|success|earlier_pending_work_kept');
 rollback to transaction_case_start;
 select year_label into l_label from study_years where study_year_no=1;
 if l_label<>:tx_previous_label then raise_application_error(-20398,'Demo committed the caller transaction: 05_search.sql/success');end if;
 dbms_output.put_line('TX_PASS|05_search.sql|success|not_committed_and_restored');
exception when others then rollback to transaction_suite_start;raise;
end;
/


prompt TRANSACTION_CASE|06_reports.sql|success
savepoint transaction_case_start;
begin
 select year_label into :tx_previous_label from study_years where study_year_no=1;
 update study_years set year_label='TX_CHECK_4' where study_year_no=1;
end;
/

set define off
whenever sqlerror continue none
set long 1000000
set longchunksize 32767
set serveroutput on
set linesize 420
set pagesize 100
set trimout on
set trimspool on
alter session set nls_date_format='YYYY-MM-DD';
column student_name format a35
column specialty_name format a32
column year_label format a10
column discipline_name format a30
column teacher_name format a65
column grading_teacher_name format a35
column academic_title format a35
column title_name format a18
column student_email format a30
column teacher_email format a30
column teacher_phone format a18
column faculty_number format a12
column grade_label format a14
column average_grade format 990.00
column rank_position format 999

variable p_faculty_number varchar2(20)
variable p_specialty_name varchar2(100)
variable p_study_year_label varchar2(30)
variable p_discipline_name varchar2(100)
begin
 :p_faculty_number := '00010001';
 :p_specialty_name := unistr('\041a\043e\043c\043f\044e\0442\044a\0440\043d\0438 \043d\0430\0443\043a\0438');
 :p_study_year_label := unistr('I \043a\0443\0440\0441');
 :p_discipline_name := unistr('\041c\0430\0442\0435\043c\0430\0442\0438\043a\0430');
end;
/
prompt REPORT_1_ACADEMIC_TRANSCRIPT_ALL_SOURCE_FIELDS
select faculty_number,student_name,student_email,specialty_name,year_label,
       discipline_name,semester_no,teacher_name,academic_title,teacher_phone,
       teacher_email,grading_teacher_name,grading_teacher_title,grading_teacher_phone,grading_teacher_email,
       academic_year_label,grade_value,grade_label,grade_date,round(average_grade,2) average_grade
from v_academic_report where faculty_number=:p_faculty_number
order by semester_no,discipline_name,academic_year_label;

prompt REPORT_2_STUDENT_AVERAGES_FILTERED_BY_SPECIALTY_AND_YEAR
select faculty_number,student_name,student_email,specialty_name,year_label,discipline_count,
       round(average_grade,2) average_grade
from v_student_averages
where specialty_name=:p_specialty_name and year_label=:p_study_year_label
order by v_student_averages.average_grade desc,student_name,faculty_number;

prompt REPORT_3_FAILED_STUDENTS_BY_DISCIPLINE
select discipline_name,faculty_number,student_name,student_email,specialty_name,
       year_label,semester_no,academic_year_label,grade_value,grade_label,grade_date,
       grading_teacher_name,grading_teacher_title,grading_teacher_phone,grading_teacher_email
from v_failed_exams where discipline_name=:p_discipline_name
order by student_name,faculty_number;

prompt REPORT_4_RANKING_WITHIN_SPECIALTY
select rank_position,faculty_number,student_name,student_email,specialty_name,year_label,
       discipline_count,round(average_grade,2) average_grade
from v_specialty_ranking where specialty_name=:p_specialty_name
order by rank_position,student_name,faculty_number;

prompt REPORT_5_TEACHER_RANKING_BY_DISCIPLINE_COUNT
select rank_position,teacher_name,title_name,teacher_phone,teacher_email,discipline_count
from v_teacher_ranking
order by rank_position,teacher_name,teacher_email;

prompt PLSQL_EXPLICIT_CURSOR_ACADEMIC_REPORT
exec university_api.print_academic_report(:p_faculty_number);
prompt PLSQL_REF_CURSOR_ACADEMIC_REPORT
variable academic_result refcursor
exec university_api.get_academic_report(:p_faculty_number,:academic_result);
print academic_result


declare n number;l_label study_years.year_label%type;
begin
 select count(*) into n from study_years where study_year_no=1 and year_label='TX_CHECK_4';
 if n<>1 then raise_application_error(-20398,'Demo lost earlier pending work: 06_reports.sql/success');end if;
 dbms_output.put_line('TX_PASS|06_reports.sql|success|earlier_pending_work_kept');
 rollback to transaction_case_start;
 select year_label into l_label from study_years where study_year_no=1;
 if l_label<>:tx_previous_label then raise_application_error(-20398,'Demo committed the caller transaction: 06_reports.sql/success');end if;
 dbms_output.put_line('TX_PASS|06_reports.sql|success|not_committed_and_restored');
exception when others then rollback to transaction_suite_start;raise;
end;
/


prompt TRANSACTION_CASE|07_validation.sql|success
savepoint transaction_case_start;
begin
 select year_label into :tx_previous_label from study_years where study_year_no=1;
 update study_years set year_label='TX_CHECK_5' where study_year_no=1;
end;
/

set define off
set serveroutput on
whenever sqlerror continue none
declare
 l_passed number:=0; l_count number; l_value number; l_math number; l_algorithm number;
 l_os number; l_os_teacher number; l_target_teacher number; l_ids sys.odcinumberlist;
 l_teacher number; l_grades university_api.t_grade_list; l_disc university_api.t_discipline_list;
 procedure assert_true(p_value boolean,p_name varchar2) is
 begin
   if p_value is null or not p_value then raise_application_error(-20999,'FAIL: '||p_name); end if;
   l_passed:=l_passed+1; dbms_output.put_line('PASS '||to_char(l_passed,'FM00')||': '||p_name);
 end;
 procedure expect_error(p_sql varchar2,p_expected number,p_name varchar2) is
   l_error number:=0;
 begin
   begin execute immediate p_sql; exception when others then l_error:=sqlcode; end;
   assert_true(l_error=p_expected,p_name||' (expected '||p_expected||', actual '||l_error||')');
 end;
begin
 savepoint suite_07;
 if user <> 'UNIVERSITY_PROJECT' then raise_application_error(-20000,'Use UNIVERSITY_PROJECT.'); end if;
 select count(*) into l_count from user_tables; assert_true(l_count=11,'Eleven project tables');
 select count(*) into l_count from user_constraints where constraint_type='R'; assert_true(l_count=12,'Twelve foreign keys');
 select count(*) into l_count from user_objects where status<>'VALID'; assert_true(l_count=0,'All schema objects VALID');
 select count(*) into l_count from user_errors; assert_true(l_count=0,'No compilation errors');
 select count(*) into l_count from students; assert_true(l_count=20,'Twenty seeded students');
 select count(*) into l_count from teachers; assert_true(l_count=6,'Six seeded teachers');
 select count(*) into l_count from disciplines; assert_true(l_count=15,'Fifteen seeded disciplines');
 select count(*) into l_count from grades; assert_true(l_count=64,'Sixty-four seeded grades');
 select count(*) into l_count from students s where (select count(*) from grades g where g.faculty_number=s.faculty_number)<2;
 assert_true(l_count=0,'Every student has at least two distinct disciplines');
 select count(*) into l_count from teachers t where (select count(distinct c.discipline_id) from discipline_teachers d join curriculum c on c.curriculum_id=d.curriculum_id where d.teacher_id=t.teacher_id)<2;
 assert_true(l_count=0,'Every teacher leads at least two disciplines');
 select count(*) into l_count from students where faculty_number='00010001' and first_name=unistr('\0410\043b\0435\043a\0441\0430\043d\0434\044a\0440');
 assert_true(l_count=1,'Leading zeroes and Cyrillic retained');

 select min(discipline_id) into l_math from disciplines where discipline_name=unistr('\041c\0430\0442\0435\043c\0430\0442\0438\043a\0430');
 select min(discipline_id) into l_algorithm from disciplines where discipline_name=unistr('\0410\043b\0433\043e\0440\0438\0442\043c\0438');
 select d.discipline_id,dt.teacher_id into l_os,l_os_teacher from disciplines d join curriculum c on c.discipline_id=d.discipline_id and c.specialty_id=1 join discipline_teachers dt on dt.curriculum_id=c.curriculum_id where d.discipline_name=unistr('\041e\043f\0435\0440\0430\0446\0438\043e\043d\043d\0438 \0441\0438\0441\0442\0435\043c\0438');
 select min(teacher_id) into l_target_teacher from discipline_teachers where curriculum_id=(select min(curriculum_id) from curriculum where discipline_id=l_math);

 expect_error(q'~declare d university_api.t_discipline_list; t number; ids sys.odcinumberlist;
 begin d(1).discipline_name:='Test'; d(1).semester_no:=1;d(1).specialty_id:=1;
 university_api.create_teacher('Test',null,'Teacher',1,'+359000000000','test@university.example',d,t,ids); end;~',
 -20030,'Reject teacher with one discipline');
 expect_error(q'~declare g university_api.t_grade_list; begin
 g(1).discipline_id:=1; g(1).teacher_id:=1;g(1).grade_value:=4; g(1).grade_date:=date '2026-06-10';
 university_api.create_student('TEST-ONE','Test',null,'Student',1,1,'test@university.example',g); end;~',
 -20031,'Reject student with one discipline');
 expect_error(q'~declare g university_api.t_grade_list; begin
 select min(discipline_id) into g(1).discipline_id from disciplines where discipline_name=unistr('\041c\0430\0442\0435\043c\0430\0442\0438\043a\0430');
 select min(discipline_id) into g(2).discipline_id from disciplines where discipline_name=unistr('\0410\043b\0433\043e\0440\0438\0442\043c\0438');
 g(1).teacher_id:=1;g(1).grade_value:=4; g(1).grade_date:=date '2026-06-10';
 g(2).grade_value:=5; g(2).grade_date:=date '2026-06-11';
 g(2).discipline_id:=g(1).discipline_id;g(2).teacher_id:=1;
 university_api.create_student('TEST-DUP','Test',null,'Student',1,1,'test@university.example',g); end;~',
 -1,'Reject duplicate student-discipline pair');
 select count(*) into l_count from students where faculty_number='TEST-DUP';
 assert_true(l_count=0,'Failed create_student rolled back all its rows');
 expect_error(q'~declare g university_api.t_grade_list; begin
 select min(discipline_id) into g(1).discipline_id from disciplines where discipline_name=unistr('\041c\0430\0442\0435\043c\0430\0442\0438\043a\0430');
 select min(discipline_id) into g(2).discipline_id from disciplines where discipline_name=unistr('\0410\043b\0433\043e\0440\0438\0442\043c\0438');
 g(1).teacher_id:=1;g(1).grade_value:=4; g(1).grade_date:=date '2026-06-10';
 g(2).grade_value:=5; g(2).grade_date:=date '2026-06-11';
 university_api.create_student('00010001','Test',null,'Student',1,1,'test@university.example',g); end;~',
 -1,'Reject duplicate faculty number');
 expect_error(q'~declare g university_api.t_grade_list; begin
 select min(discipline_id) into g(1).discipline_id from disciplines where discipline_name=unistr('\041c\0430\0442\0435\043c\0430\0442\0438\043a\0430');
 select min(discipline_id) into g(2).discipline_id from disciplines where discipline_name=unistr('\0410\043b\0433\043e\0440\0438\0442\043c\0438');
 g(1).teacher_id:=1;g(1).grade_value:=4; g(1).grade_date:=date '2026-06-10';
 g(2).grade_value:=5; g(2).grade_date:=date '2026-06-11';
 university_api.create_student('TEST-FK','Test',null,'Student',999999,1,'test@university.example',g); end;~',
 -2291,'Reject missing specialty');
 expect_error('begin university_api.set_grade(''00010001'','||l_math||',2.5,date ''2026-06-10''); end;',
 -2291,'Reject fractional grade without rounding');
 expect_error('begin university_api.set_grade(''00010001'','||l_math||',7,date ''2026-06-10''); end;',
 -2291,'Reject grade outside scale');
 expect_error('begin university_api.set_grade(''00010001'','||l_math||',5,null); end;',
 -1407,'Reject null grade date');
 expect_error(q'~insert into grade_scale values(7,'Invalid',1)~',-2290,'CHECK rejects invalid scale value');
 expect_error(q'~insert into semesters values(100,1,0)~',-2290,'CHECK rejects invalid semester mapping');
 expect_error(q'~declare g university_api.t_grade_list; begin
 select min(discipline_id) into g(1).discipline_id from disciplines where discipline_name=unistr('\041c\0430\0442\0435\043c\0430\0442\0438\043a\0430');
 select min(discipline_id) into g(2).discipline_id from disciplines where discipline_name=unistr('\0410\043b\0433\043e\0440\0438\0442\043c\0438');
 g(1).teacher_id:=1;g(1).grade_value:=4; g(1).grade_date:=date '2026-06-10';
 g(2).grade_value:=5; g(2).grade_date:=date '2026-06-11';
 university_api.create_student('TEST-EMAIL','Test',null,'Student',1,1,'invalid',g); end;~',
 -2290,'Reject invalid email form');
 expect_error(q'~update students set email='direct@university.example' where faculty_number='00010001'~',
 -20020,'Direct core DML is guarded');
 expect_error('begin university_api.replace_teacher('||l_os||','||l_os_teacher||','||l_target_teacher||',p_specialty=>1); end;',
 -2292,'Referenced grading assignment cannot be replaced');
 select teacher_id into l_value from discipline_teachers where curriculum_id=(select min(curriculum_id) from curriculum where discipline_id=l_os);
 assert_true(l_value=l_os_teacher,'Rejected reassignment restored original teacher');

 expect_error('begin university_api.set_grade(''MISSING-STUDENT'','||l_math||',4,date ''2026-06-10''); end;',
 -20141,'Reject grade for missing student');
 expect_error('begin university_api.set_grade(''00010001'',999999,4,date ''2026-06-10''); end;',
 -20141,'Reject grade for missing discipline');
 expect_error('begin university_api.assign_teacher('||l_os||',999999,p_specialty=>1); end;',
 -2291,'Reject discipline with missing teacher');
 expect_error('begin university_api.update_curriculum('||university_api.curriculum_for('00010001',l_os)||',999999); end;',
 -2291,'Reject discipline with missing semester');
 expect_error(q'~begin university_api.update_teacher(~'||l_os_teacher||q'~,'Test',null,'Teacher',999999,'+359000000000','test@university.example'); end;~',
 -2291,'Reject teacher with missing academic title');

 assert_true(not university_api.write_allowed,'Write guard reset after failures');

 select average_grade into l_value from v_student_averages where faculty_number='00010001';
 assert_true(l_value=6,'Academic average matches hand calculation');
 select count(*) into l_count from v_specialty_ranking where faculty_number in('00010001','00010004') and rank_position=1 and average_grade=6;
 assert_true(l_count=2,'Equal averages share DENSE_RANK position');
 select rank_position into l_value from v_specialty_ranking where faculty_number='00010016';
 assert_true(l_value=2,'Next distinct average has dense rank two');
 select count(*) into l_count from v_failed_exams where discipline_id=l_math and faculty_number in('00010003','00010006');
 assert_true(l_count=2,'Failed report matches two expected mathematics students');
 select sum(discipline_count) into l_value from v_teacher_ranking;
 assert_true(l_value=18,'Teacher counts total distinct assignments independently of grades');

 savepoint validation_correction;
 university_api.set_grade('00010001',l_math,2,date '2026-06-15');
 select average_grade into l_value from v_student_averages where faculty_number='00010001';
 assert_true(l_value=5,'Grade correction changes average from six to five');
 select rank_position into l_value from v_specialty_ranking where faculty_number='00010001';
 assert_true(l_value=3,'Grade correction changes ranking');
 rollback to validation_correction;
 select average_grade into l_value from v_student_averages where faculty_number='00010001';
 assert_true(l_value=6,'Caller rollback restores original average');

 savepoint validation_rename;
 university_api.rename_student_number('00010001','TEST-RENAME');
 select count(*) into l_count from grades where faculty_number='TEST-RENAME';
 assert_true(l_count=4,'Faculty number correction preserves all grades');
 select count(*) into l_count from students where faculty_number='00010001';
 assert_true(l_count=0,'Old faculty number removed consistently during correction');
 rollback to validation_rename;

 savepoint validation_teacher;
 l_disc(1).discipline_name:='Test A'; l_disc(1).semester_no:=1;l_disc(1).specialty_id:=1;
 l_disc(2).discipline_name:='Test B'; l_disc(2).semester_no:=2;l_disc(2).specialty_id:=1;
 university_api.create_teacher('Test',null,'Teacher',1,'+359000000000','test@university.example',l_disc,l_teacher,l_ids);
 select count(*) into l_count from discipline_teachers where teacher_id=l_teacher;
 assert_true(l_count=2 and l_ids.count=2,'Teacher and two disciplines created atomically');
 rollback to validation_teacher;

 university_api.validate_rules;
 select count(*) into l_count from students;
 assert_true(l_count=20,'Validation leaves seed student count unchanged');
 select count(*) into l_count from teachers;
 assert_true(l_count=6,'Validation leaves seed teacher count unchanged');
 select count(*) into l_count from disciplines;
 assert_true(l_count=15,'Validation leaves seed discipline count unchanged');
 select count(*) into l_count from grades;
 assert_true(l_count=64,'Validation leaves seed grade count unchanged');
 rollback to suite_07;
 dbms_output.put_line('VALIDATION_PASSED: '||l_passed||' checks');
exception when others then rollback to suite_07;raise;
end;
/


declare n number;l_label study_years.year_label%type;
begin
 select count(*) into n from study_years where study_year_no=1 and year_label='TX_CHECK_5';
 if n<>1 then raise_application_error(-20398,'Demo lost earlier pending work: 07_validation.sql/success');end if;
 dbms_output.put_line('TX_PASS|07_validation.sql|success|earlier_pending_work_kept');
 rollback to transaction_case_start;
 select year_label into l_label from study_years where study_year_no=1;
 if l_label<>:tx_previous_label then raise_application_error(-20398,'Demo committed the caller transaction: 07_validation.sql/success');end if;
 dbms_output.put_line('TX_PASS|07_validation.sql|success|not_committed_and_restored');
exception when others then rollback to transaction_suite_start;raise;
end;
/


prompt TRANSACTION_CASE|07_validation.sql|injected_failure
savepoint transaction_case_start;
begin
 select year_label into :tx_previous_label from study_years where study_year_no=1;
 update study_years set year_label='TX_CHECK_6' where study_year_no=1;
end;
/

set define off
set serveroutput on
whenever sqlerror continue none
declare
 l_passed number:=0; l_count number; l_value number; l_math number; l_algorithm number;
 l_os number; l_os_teacher number; l_target_teacher number; l_ids sys.odcinumberlist;
 l_teacher number; l_grades university_api.t_grade_list; l_disc university_api.t_discipline_list;
 procedure assert_true(p_value boolean,p_name varchar2) is
 begin
   if p_value is null or not p_value then raise_application_error(-20999,'FAIL: '||p_name); end if;
   l_passed:=l_passed+1; dbms_output.put_line('PASS '||to_char(l_passed,'FM00')||': '||p_name);
 end;
 procedure expect_error(p_sql varchar2,p_expected number,p_name varchar2) is
   l_error number:=0;
 begin
   begin execute immediate p_sql; exception when others then l_error:=sqlcode; end;
   assert_true(l_error=p_expected,p_name||' (expected '||p_expected||', actual '||l_error||')');
 end;
begin
 savepoint suite_07;
 raise_application_error(-20399,'Injected demo failure');

 if user <> 'UNIVERSITY_PROJECT' then raise_application_error(-20000,'Use UNIVERSITY_PROJECT.'); end if;
 select count(*) into l_count from user_tables; assert_true(l_count=11,'Eleven project tables');
 select count(*) into l_count from user_constraints where constraint_type='R'; assert_true(l_count=12,'Twelve foreign keys');
 select count(*) into l_count from user_objects where status<>'VALID'; assert_true(l_count=0,'All schema objects VALID');
 select count(*) into l_count from user_errors; assert_true(l_count=0,'No compilation errors');
 select count(*) into l_count from students; assert_true(l_count=20,'Twenty seeded students');
 select count(*) into l_count from teachers; assert_true(l_count=6,'Six seeded teachers');
 select count(*) into l_count from disciplines; assert_true(l_count=15,'Fifteen seeded disciplines');
 select count(*) into l_count from grades; assert_true(l_count=64,'Sixty-four seeded grades');
 select count(*) into l_count from students s where (select count(*) from grades g where g.faculty_number=s.faculty_number)<2;
 assert_true(l_count=0,'Every student has at least two distinct disciplines');
 select count(*) into l_count from teachers t where (select count(distinct c.discipline_id) from discipline_teachers d join curriculum c on c.curriculum_id=d.curriculum_id where d.teacher_id=t.teacher_id)<2;
 assert_true(l_count=0,'Every teacher leads at least two disciplines');
 select count(*) into l_count from students where faculty_number='00010001' and first_name=unistr('\0410\043b\0435\043a\0441\0430\043d\0434\044a\0440');
 assert_true(l_count=1,'Leading zeroes and Cyrillic retained');

 select min(discipline_id) into l_math from disciplines where discipline_name=unistr('\041c\0430\0442\0435\043c\0430\0442\0438\043a\0430');
 select min(discipline_id) into l_algorithm from disciplines where discipline_name=unistr('\0410\043b\0433\043e\0440\0438\0442\043c\0438');
 select d.discipline_id,dt.teacher_id into l_os,l_os_teacher from disciplines d join curriculum c on c.discipline_id=d.discipline_id and c.specialty_id=1 join discipline_teachers dt on dt.curriculum_id=c.curriculum_id where d.discipline_name=unistr('\041e\043f\0435\0440\0430\0446\0438\043e\043d\043d\0438 \0441\0438\0441\0442\0435\043c\0438');
 select min(teacher_id) into l_target_teacher from discipline_teachers where curriculum_id=(select min(curriculum_id) from curriculum where discipline_id=l_math);

 expect_error(q'~declare d university_api.t_discipline_list; t number; ids sys.odcinumberlist;
 begin d(1).discipline_name:='Test'; d(1).semester_no:=1;d(1).specialty_id:=1;
 university_api.create_teacher('Test',null,'Teacher',1,'+359000000000','test@university.example',d,t,ids); end;~',
 -20030,'Reject teacher with one discipline');
 expect_error(q'~declare g university_api.t_grade_list; begin
 g(1).discipline_id:=1; g(1).teacher_id:=1;g(1).grade_value:=4; g(1).grade_date:=date '2026-06-10';
 university_api.create_student('TEST-ONE','Test',null,'Student',1,1,'test@university.example',g); end;~',
 -20031,'Reject student with one discipline');
 expect_error(q'~declare g university_api.t_grade_list; begin
 select min(discipline_id) into g(1).discipline_id from disciplines where discipline_name=unistr('\041c\0430\0442\0435\043c\0430\0442\0438\043a\0430');
 select min(discipline_id) into g(2).discipline_id from disciplines where discipline_name=unistr('\0410\043b\0433\043e\0440\0438\0442\043c\0438');
 g(1).teacher_id:=1;g(1).grade_value:=4; g(1).grade_date:=date '2026-06-10';
 g(2).grade_value:=5; g(2).grade_date:=date '2026-06-11';
 g(2).discipline_id:=g(1).discipline_id;g(2).teacher_id:=1;
 university_api.create_student('TEST-DUP','Test',null,'Student',1,1,'test@university.example',g); end;~',
 -1,'Reject duplicate student-discipline pair');
 select count(*) into l_count from students where faculty_number='TEST-DUP';
 assert_true(l_count=0,'Failed create_student rolled back all its rows');
 expect_error(q'~declare g university_api.t_grade_list; begin
 select min(discipline_id) into g(1).discipline_id from disciplines where discipline_name=unistr('\041c\0430\0442\0435\043c\0430\0442\0438\043a\0430');
 select min(discipline_id) into g(2).discipline_id from disciplines where discipline_name=unistr('\0410\043b\0433\043e\0440\0438\0442\043c\0438');
 g(1).teacher_id:=1;g(1).grade_value:=4; g(1).grade_date:=date '2026-06-10';
 g(2).grade_value:=5; g(2).grade_date:=date '2026-06-11';
 university_api.create_student('00010001','Test',null,'Student',1,1,'test@university.example',g); end;~',
 -1,'Reject duplicate faculty number');
 expect_error(q'~declare g university_api.t_grade_list; begin
 select min(discipline_id) into g(1).discipline_id from disciplines where discipline_name=unistr('\041c\0430\0442\0435\043c\0430\0442\0438\043a\0430');
 select min(discipline_id) into g(2).discipline_id from disciplines where discipline_name=unistr('\0410\043b\0433\043e\0440\0438\0442\043c\0438');
 g(1).teacher_id:=1;g(1).grade_value:=4; g(1).grade_date:=date '2026-06-10';
 g(2).grade_value:=5; g(2).grade_date:=date '2026-06-11';
 university_api.create_student('TEST-FK','Test',null,'Student',999999,1,'test@university.example',g); end;~',
 -2291,'Reject missing specialty');
 expect_error('begin university_api.set_grade(''00010001'','||l_math||',2.5,date ''2026-06-10''); end;',
 -2291,'Reject fractional grade without rounding');
 expect_error('begin university_api.set_grade(''00010001'','||l_math||',7,date ''2026-06-10''); end;',
 -2291,'Reject grade outside scale');
 expect_error('begin university_api.set_grade(''00010001'','||l_math||',5,null); end;',
 -1407,'Reject null grade date');
 expect_error(q'~insert into grade_scale values(7,'Invalid',1)~',-2290,'CHECK rejects invalid scale value');
 expect_error(q'~insert into semesters values(100,1,0)~',-2290,'CHECK rejects invalid semester mapping');
 expect_error(q'~declare g university_api.t_grade_list; begin
 select min(discipline_id) into g(1).discipline_id from disciplines where discipline_name=unistr('\041c\0430\0442\0435\043c\0430\0442\0438\043a\0430');
 select min(discipline_id) into g(2).discipline_id from disciplines where discipline_name=unistr('\0410\043b\0433\043e\0440\0438\0442\043c\0438');
 g(1).teacher_id:=1;g(1).grade_value:=4; g(1).grade_date:=date '2026-06-10';
 g(2).grade_value:=5; g(2).grade_date:=date '2026-06-11';
 university_api.create_student('TEST-EMAIL','Test',null,'Student',1,1,'invalid',g); end;~',
 -2290,'Reject invalid email form');
 expect_error(q'~update students set email='direct@university.example' where faculty_number='00010001'~',
 -20020,'Direct core DML is guarded');
 expect_error('begin university_api.replace_teacher('||l_os||','||l_os_teacher||','||l_target_teacher||',p_specialty=>1); end;',
 -2292,'Referenced grading assignment cannot be replaced');
 select teacher_id into l_value from discipline_teachers where curriculum_id=(select min(curriculum_id) from curriculum where discipline_id=l_os);
 assert_true(l_value=l_os_teacher,'Rejected reassignment restored original teacher');

 expect_error('begin university_api.set_grade(''MISSING-STUDENT'','||l_math||',4,date ''2026-06-10''); end;',
 -20141,'Reject grade for missing student');
 expect_error('begin university_api.set_grade(''00010001'',999999,4,date ''2026-06-10''); end;',
 -20141,'Reject grade for missing discipline');
 expect_error('begin university_api.assign_teacher('||l_os||',999999,p_specialty=>1); end;',
 -2291,'Reject discipline with missing teacher');
 expect_error('begin university_api.update_curriculum('||university_api.curriculum_for('00010001',l_os)||',999999); end;',
 -2291,'Reject discipline with missing semester');
 expect_error(q'~begin university_api.update_teacher(~'||l_os_teacher||q'~,'Test',null,'Teacher',999999,'+359000000000','test@university.example'); end;~',
 -2291,'Reject teacher with missing academic title');

 assert_true(not university_api.write_allowed,'Write guard reset after failures');

 select average_grade into l_value from v_student_averages where faculty_number='00010001';
 assert_true(l_value=6,'Academic average matches hand calculation');
 select count(*) into l_count from v_specialty_ranking where faculty_number in('00010001','00010004') and rank_position=1 and average_grade=6;
 assert_true(l_count=2,'Equal averages share DENSE_RANK position');
 select rank_position into l_value from v_specialty_ranking where faculty_number='00010016';
 assert_true(l_value=2,'Next distinct average has dense rank two');
 select count(*) into l_count from v_failed_exams where discipline_id=l_math and faculty_number in('00010003','00010006');
 assert_true(l_count=2,'Failed report matches two expected mathematics students');
 select sum(discipline_count) into l_value from v_teacher_ranking;
 assert_true(l_value=18,'Teacher counts total distinct assignments independently of grades');

 savepoint validation_correction;
 university_api.set_grade('00010001',l_math,2,date '2026-06-15');
 select average_grade into l_value from v_student_averages where faculty_number='00010001';
 assert_true(l_value=5,'Grade correction changes average from six to five');
 select rank_position into l_value from v_specialty_ranking where faculty_number='00010001';
 assert_true(l_value=3,'Grade correction changes ranking');
 rollback to validation_correction;
 select average_grade into l_value from v_student_averages where faculty_number='00010001';
 assert_true(l_value=6,'Caller rollback restores original average');

 savepoint validation_rename;
 university_api.rename_student_number('00010001','TEST-RENAME');
 select count(*) into l_count from grades where faculty_number='TEST-RENAME';
 assert_true(l_count=4,'Faculty number correction preserves all grades');
 select count(*) into l_count from students where faculty_number='00010001';
 assert_true(l_count=0,'Old faculty number removed consistently during correction');
 rollback to validation_rename;

 savepoint validation_teacher;
 l_disc(1).discipline_name:='Test A'; l_disc(1).semester_no:=1;l_disc(1).specialty_id:=1;
 l_disc(2).discipline_name:='Test B'; l_disc(2).semester_no:=2;l_disc(2).specialty_id:=1;
 university_api.create_teacher('Test',null,'Teacher',1,'+359000000000','test@university.example',l_disc,l_teacher,l_ids);
 select count(*) into l_count from discipline_teachers where teacher_id=l_teacher;
 assert_true(l_count=2 and l_ids.count=2,'Teacher and two disciplines created atomically');
 rollback to validation_teacher;

 university_api.validate_rules;
 select count(*) into l_count from students;
 assert_true(l_count=20,'Validation leaves seed student count unchanged');
 select count(*) into l_count from teachers;
 assert_true(l_count=6,'Validation leaves seed teacher count unchanged');
 select count(*) into l_count from disciplines;
 assert_true(l_count=15,'Validation leaves seed discipline count unchanged');
 select count(*) into l_count from grades;
 assert_true(l_count=64,'Validation leaves seed grade count unchanged');
 rollback to suite_07;
 dbms_output.put_line('VALIDATION_PASSED: '||l_passed||' checks');
exception when others then rollback to suite_07;raise;
end;
/


declare n number;l_label study_years.year_label%type;
begin
 select count(*) into n from study_years where study_year_no=1 and year_label='TX_CHECK_6';
 if n<>1 then raise_application_error(-20398,'Demo lost earlier pending work: 07_validation.sql/injected_failure');end if;
 dbms_output.put_line('TX_PASS|07_validation.sql|injected_failure|earlier_pending_work_kept');
 rollback to transaction_case_start;
 select year_label into l_label from study_years where study_year_no=1;
 if l_label<>:tx_previous_label then raise_application_error(-20398,'Demo committed the caller transaction: 07_validation.sql/injected_failure');end if;
 dbms_output.put_line('TX_PASS|07_validation.sql|injected_failure|not_committed_and_restored');
exception when others then rollback to transaction_suite_start;raise;
end;
/


prompt TRANSACTION_CASE|09_sample_data.sql|success
savepoint transaction_case_start;
begin
 select year_label into :tx_previous_label from study_years where study_year_no=1;
 update study_years set year_label='TX_CHECK_7' where study_year_no=1;
end;
/

-- Human-readable sample data; uses the same lists as script 33.
-- Eleven base-table lists. F5 as UNIVERSITY_PROJECT. Read-only.
set define off
set serveroutput on size unlimited
set linesize 420
whenever sqlerror continue none
begin
 if user<>'UNIVERSITY_PROJECT' then raise_application_error(-20000,'Use UNIVERSITY_PROJECT.');end if;
end;
/
set pagesize 100
set null '<NULL>'
alter session set nls_date_format='YYYY-MM-DD HH24:MI:SS';
-- Each section resets its optional inputs to NULL (all records).
-- Edit a parameter assignment in the selected section to apply a filter.
column faculty_number format a12 word_wrapped
column specialty_name format a28 word_wrapped
column title_name format a20 word_wrapped
column year_label format a10 word_wrapped
column discipline_name format a30 word_wrapped
column first_name format a14 word_wrapped
column middle_name format a14 word_wrapped
column last_name format a14 word_wrapped
column email format a32 word_wrapped
column student_name format a32 word_wrapped
column teacher_name format a32 word_wrapped
column student_email format a32 word_wrapped
column phone format a18 word_wrapped
column teacher_phone format a18 word_wrapped
column teacher_email format a32 word_wrapped
column academic_year_label format a12 word_wrapped
column grade_label format a14 word_wrapped
column passing_status format a7 word_wrapped
column grade_date format a19 word_wrapped
column study_year_no format 9999
column semester_no format 9999
column term_no format 9999
column grade_value format 9999
column is_passing format 9999
column academic_year format 9999

prompt TABLE_SPECIALTIES
-- Corresponding procedure: list_specialties.
variable p_keyword varchar2(4000)
exec :p_keyword:=null;
variable l_keyword varchar2(4000)
begin
 :l_keyword:=case when trim(:p_keyword) is null then null else '%'||replace(replace(replace(upper(trim(:p_keyword)),'\','\\'),'%','\%'),'_','\_')||'%' end;
end;
/
select s.specialty_name as specialty_name
from specialties s
where (:l_keyword is null or upper(s.specialty_name) like :l_keyword escape '\')
order by s.specialty_name;

prompt TABLE_ACADEMIC_TITLES
-- Corresponding procedure: list_academic_titles.
variable p_keyword varchar2(4000)
exec :p_keyword:=null;
variable l_keyword varchar2(4000)
begin
 :l_keyword:=case when trim(:p_keyword) is null then null else '%'||replace(replace(replace(upper(trim(:p_keyword)),'\','\\'),'%','\%'),'_','\_')||'%' end;
end;
/
select a.title_name as title_name
from academic_titles a
where (:l_keyword is null or upper(a.title_name) like :l_keyword escape '\')
order by a.title_name;

prompt TABLE_STUDY_YEARS
-- Corresponding procedure: list_study_years.
variable p_keyword varchar2(4000)
exec :p_keyword:=null;
variable l_keyword varchar2(4000)
begin
 :l_keyword:=case when trim(:p_keyword) is null then null else '%'||replace(replace(replace(upper(trim(:p_keyword)),'\','\\'),'%','\%'),'_','\_')||'%' end;
end;
/
select y.study_year_no as study_year_no,
       y.year_label as year_label
from study_years y
where (:l_keyword is null or upper(y.year_label) like :l_keyword escape '\')
order by y.study_year_no;

prompt TABLE_SEMESTERS
-- Corresponding procedure: list_semesters.
variable p_year_keyword varchar2(4000)
exec :p_year_keyword:=null;
variable p_term_no number
exec :p_term_no:=null;
variable l_year_keyword varchar2(4000)
begin
 :l_year_keyword:=case when trim(:p_year_keyword) is null then null else '%'||replace(replace(replace(upper(trim(:p_year_keyword)),'\','\\'),'%','\%'),'_','\_')||'%' end;
end;
/
select s.semester_no as semester_no,
       y.year_label as year_label,
       s.study_year_no as study_year_no,
       s.term_no as term_no
from semesters s join study_years y on y.study_year_no=s.study_year_no
where (:l_year_keyword is null or upper(y.year_label) like :l_year_keyword escape '\')
  and (:p_term_no is null or s.term_no=:p_term_no)
order by s.semester_no;

prompt TABLE_GRADE_SCALE
-- Corresponding procedure: list_grade_scale.
variable p_min_grade number
exec :p_min_grade:=null;
variable p_is_passing number
exec :p_is_passing:=null;
select g.grade_value as grade_value,
       g.grade_label as grade_label,
       g.is_passing as is_passing,
       case g.is_passing when 1 then 'PASS' else 'FAIL' end as passing_status
from grade_scale g
where (:p_min_grade is null or g.grade_value>=:p_min_grade)
  and (:p_is_passing is null or g.is_passing=:p_is_passing)
order by g.grade_value;

prompt TABLE_STUDENTS
-- Corresponding procedure: list_students.
variable p_keyword varchar2(4000)
exec :p_keyword:=null;
variable p_specialty_keyword varchar2(4000)
exec :p_specialty_keyword:=null;
variable p_year_keyword varchar2(4000)
exec :p_year_keyword:=null;
variable l_keyword varchar2(4000)
begin
 :l_keyword:=case when trim(:p_keyword) is null then null else '%'||replace(replace(replace(upper(trim(:p_keyword)),'\','\\'),'%','\%'),'_','\_')||'%' end;
end;
/
variable l_specialty_keyword varchar2(4000)
begin
 :l_specialty_keyword:=case when trim(:p_specialty_keyword) is null then null else '%'||replace(replace(replace(upper(trim(:p_specialty_keyword)),'\','\\'),'%','\%'),'_','\_')||'%' end;
end;
/
variable l_year_keyword varchar2(4000)
begin
 :l_year_keyword:=case when trim(:p_year_keyword) is null then null else '%'||replace(replace(replace(upper(trim(:p_year_keyword)),'\','\\'),'%','\%'),'_','\_')||'%' end;
end;
/
select s.faculty_number as faculty_number,
       s.first_name as first_name,
       s.middle_name as middle_name,
       s.last_name as last_name,
       sp.specialty_name as specialty_name,
       y.year_label as year_label,
       s.study_year_no as study_year_no,
       s.email as email
from students s join specialties sp on sp.specialty_id=s.specialty_id
join study_years y on y.study_year_no=s.study_year_no
where (:l_keyword is null or upper(s.first_name||' '||case when s.middle_name is not null then s.middle_name||' ' end||s.last_name) like :l_keyword escape '\')
  and (:l_specialty_keyword is null or upper(sp.specialty_name) like :l_specialty_keyword escape '\')
  and (:l_year_keyword is null or upper(y.year_label) like :l_year_keyword escape '\')
order by s.last_name,s.first_name,s.middle_name,s.faculty_number;

prompt TABLE_TEACHERS
-- Corresponding procedure: list_teachers.
variable p_keyword varchar2(4000)
exec :p_keyword:=null;
variable p_title_keyword varchar2(4000)
exec :p_title_keyword:=null;
variable l_keyword varchar2(4000)
begin
 :l_keyword:=case when trim(:p_keyword) is null then null else '%'||replace(replace(replace(upper(trim(:p_keyword)),'\','\\'),'%','\%'),'_','\_')||'%' end;
end;
/
variable l_title_keyword varchar2(4000)
begin
 :l_title_keyword:=case when trim(:p_title_keyword) is null then null else '%'||replace(replace(replace(upper(trim(:p_title_keyword)),'\','\\'),'%','\%'),'_','\_')||'%' end;
end;
/
select t.first_name as first_name,
       t.middle_name as middle_name,
       t.last_name as last_name,
       a.title_name as title_name,
       t.phone as phone,
       t.email as email
from teachers t join academic_titles a on a.title_id=t.title_id
where (:l_keyword is null or upper(t.first_name||' '||case when t.middle_name is not null then t.middle_name||' ' end||t.last_name) like :l_keyword escape '\')
  and (:l_title_keyword is null or upper(a.title_name) like :l_title_keyword escape '\')
order by t.last_name,t.first_name,t.middle_name,t.email,t.teacher_id;

prompt TABLE_DISCIPLINES
-- Corresponding procedure: list_disciplines.
variable p_keyword varchar2(4000)
exec :p_keyword:=null;
variable l_keyword varchar2(4000)
begin
 :l_keyword:=case when trim(:p_keyword) is null then null else '%'||replace(replace(replace(upper(trim(:p_keyword)),'\','\\'),'%','\%'),'_','\_')||'%' end;
end;
/
select d.discipline_name as discipline_name
from disciplines d
where (:l_keyword is null or upper(d.discipline_name) like :l_keyword escape '\')
order by d.discipline_name,d.discipline_id;

prompt TABLE_CURRICULUM
-- Corresponding procedure: list_curriculum.
variable p_discipline_keyword varchar2(4000)
exec :p_discipline_keyword:=null;
variable p_specialty_keyword varchar2(4000)
exec :p_specialty_keyword:=null;
variable p_semester_no number
exec :p_semester_no:=null;
variable l_discipline_keyword varchar2(4000)
begin
 :l_discipline_keyword:=case when trim(:p_discipline_keyword) is null then null else '%'||replace(replace(replace(upper(trim(:p_discipline_keyword)),'\','\\'),'%','\%'),'_','\_')||'%' end;
end;
/
variable l_specialty_keyword varchar2(4000)
begin
 :l_specialty_keyword:=case when trim(:p_specialty_keyword) is null then null else '%'||replace(replace(replace(upper(trim(:p_specialty_keyword)),'\','\\'),'%','\%'),'_','\_')||'%' end;
end;
/
select sp.specialty_name as specialty_name,
       d.discipline_name as discipline_name,
       c.semester_no as semester_no,
       y.year_label as year_label,
       se.term_no as term_no
from curriculum c join specialties sp on sp.specialty_id=c.specialty_id
join disciplines d on d.discipline_id=c.discipline_id
join semesters se on se.semester_no=c.semester_no join study_years y on y.study_year_no=se.study_year_no
where (:l_discipline_keyword is null or upper(d.discipline_name) like :l_discipline_keyword escape '\')
  and (:l_specialty_keyword is null or upper(sp.specialty_name) like :l_specialty_keyword escape '\')
  and (:p_semester_no is null or c.semester_no=:p_semester_no)
order by sp.specialty_name,c.semester_no,d.discipline_name,c.curriculum_id;

prompt TABLE_DISCIPLINE_TEACHERS
-- Corresponding procedure: list_teaching_assignments.
variable p_discipline_keyword varchar2(4000)
exec :p_discipline_keyword:=null;
variable p_teacher_keyword varchar2(4000)
exec :p_teacher_keyword:=null;
variable p_specialty_keyword varchar2(4000)
exec :p_specialty_keyword:=null;
variable p_academic_year number
exec :p_academic_year:=null;
variable l_discipline_keyword varchar2(4000)
begin
 :l_discipline_keyword:=case when trim(:p_discipline_keyword) is null then null else '%'||replace(replace(replace(upper(trim(:p_discipline_keyword)),'\','\\'),'%','\%'),'_','\_')||'%' end;
end;
/
variable l_teacher_keyword varchar2(4000)
begin
 :l_teacher_keyword:=case when trim(:p_teacher_keyword) is null then null else '%'||replace(replace(replace(upper(trim(:p_teacher_keyword)),'\','\\'),'%','\%'),'_','\_')||'%' end;
end;
/
variable l_specialty_keyword varchar2(4000)
begin
 :l_specialty_keyword:=case when trim(:p_specialty_keyword) is null then null else '%'||replace(replace(replace(upper(trim(:p_specialty_keyword)),'\','\\'),'%','\%'),'_','\_')||'%' end;
end;
/
select d.discipline_name as discipline_name,
       sp.specialty_name as specialty_name,
       c.semester_no as semester_no,
       t.first_name||' '||case when t.middle_name is not null then t.middle_name||' ' end||t.last_name as teacher_name,
       a.title_name as title_name,
       t.phone as phone,
       t.email as email,
       dt.academic_year as academic_year,
       to_char(dt.academic_year,'FM0000')||'/'||to_char(dt.academic_year+1,'FM0000') as academic_year_label
from discipline_teachers dt join curriculum c on c.curriculum_id=dt.curriculum_id
join disciplines d on d.discipline_id=c.discipline_id join specialties sp on sp.specialty_id=c.specialty_id
join teachers t on t.teacher_id=dt.teacher_id join academic_titles a on a.title_id=t.title_id
where (:l_discipline_keyword is null or upper(d.discipline_name) like :l_discipline_keyword escape '\')
  and (:l_teacher_keyword is null or upper(t.first_name||' '||case when t.middle_name is not null then t.middle_name||' ' end||t.last_name) like :l_teacher_keyword escape '\')
  and (:l_specialty_keyword is null or upper(sp.specialty_name) like :l_specialty_keyword escape '\')
  and (:p_academic_year is null or dt.academic_year=:p_academic_year)
order by dt.academic_year,sp.specialty_name,c.semester_no,d.discipline_name,t.last_name,t.first_name,dt.curriculum_id,dt.teacher_id;

prompt TABLE_GRADES
-- Corresponding procedure: list_grades.
variable p_faculty_number varchar2(4000)
exec :p_faculty_number:=null;
variable p_discipline_keyword varchar2(4000)
exec :p_discipline_keyword:=null;
variable p_specialty_keyword varchar2(4000)
exec :p_specialty_keyword:=null;
variable p_academic_year number
exec :p_academic_year:=null;
variable p_min_grade number
exec :p_min_grade:=null;
variable l_discipline_keyword varchar2(4000)
begin
 :l_discipline_keyword:=case when trim(:p_discipline_keyword) is null then null else '%'||replace(replace(replace(upper(trim(:p_discipline_keyword)),'\','\\'),'%','\%'),'_','\_')||'%' end;
end;
/
variable l_specialty_keyword varchar2(4000)
begin
 :l_specialty_keyword:=case when trim(:p_specialty_keyword) is null then null else '%'||replace(replace(replace(upper(trim(:p_specialty_keyword)),'\','\\'),'%','\%'),'_','\_')||'%' end;
end;
/
select g.faculty_number as faculty_number,
       s.first_name||' '||case when s.middle_name is not null then s.middle_name||' ' end||s.last_name as student_name,
       s.email as student_email,
       sp.specialty_name as specialty_name,
       y.year_label as year_label,
       d.discipline_name as discipline_name,
       c.semester_no as semester_no,
       g.grade_value as grade_value,
       gs.grade_label as grade_label,
       gs.is_passing as is_passing,
       g.grade_date as grade_date,
       t.first_name||' '||case when t.middle_name is not null then t.middle_name||' ' end||t.last_name as teacher_name,
       a.title_name as title_name,
       t.phone as teacher_phone,
       t.email as teacher_email,
       g.academic_year as academic_year,
       to_char(g.academic_year,'FM0000')||'/'||to_char(g.academic_year+1,'FM0000') as academic_year_label
from grades g join students s on s.faculty_number=g.faculty_number
join curriculum c on c.curriculum_id=g.curriculum_id join disciplines d on d.discipline_id=c.discipline_id
join specialties sp on sp.specialty_id=c.specialty_id join study_years y on y.study_year_no=s.study_year_no
join grade_scale gs on gs.grade_value=g.grade_value
join teachers t on t.teacher_id=g.teacher_id join academic_titles a on a.title_id=t.title_id
where (trim(:p_faculty_number) is null or g.faculty_number=trim(:p_faculty_number))
  and (:l_discipline_keyword is null or upper(d.discipline_name) like :l_discipline_keyword escape '\')
  and (:l_specialty_keyword is null or upper(sp.specialty_name) like :l_specialty_keyword escape '\')
  and (:p_academic_year is null or g.academic_year=:p_academic_year)
  and (:p_min_grade is null or g.grade_value>=:p_min_grade)
order by s.last_name,s.first_name,g.faculty_number,c.semester_no,d.discipline_name,g.academic_year,g.curriculum_id;

prompt TABLE_SELECTS_COMPLETED: 11 lists


declare n number;l_label study_years.year_label%type;
begin
 select count(*) into n from study_years where study_year_no=1 and year_label='TX_CHECK_7';
 if n<>1 then raise_application_error(-20398,'Demo lost earlier pending work: 09_sample_data.sql/success');end if;
 dbms_output.put_line('TX_PASS|09_sample_data.sql|success|earlier_pending_work_kept');
 rollback to transaction_case_start;
 select year_label into l_label from study_years where study_year_no=1;
 if l_label<>:tx_previous_label then raise_application_error(-20398,'Demo committed the caller transaction: 09_sample_data.sql/success');end if;
 dbms_output.put_line('TX_PASS|09_sample_data.sql|success|not_committed_and_restored');
exception when others then rollback to transaction_suite_start;raise;
end;
/


prompt TRANSACTION_CASE|11_lesson_demo.sql|success
savepoint transaction_case_start;
begin
 select year_label into :tx_previous_label from study_years where study_year_no=1;
 update study_years set year_label='TX_CHECK_8' where study_year_no=1;
end;
/

set define off
set serveroutput on
whenever sqlerror continue none
prompt LESSON DEMONSTRATION: changes will be rolled back

declare
 l_teacher number; l_d1 number; l_d2 number; l_d3 number;
 l_title number; l_specialty number; l_year number;
begin
 savepoint lesson_demo;
 select min(title_id) into l_title from academic_titles;
 select min(specialty_id) into l_specialty from specialties;
 select min(study_year_no) into l_year from study_years;
 teacher_ins('Demo',null,'Teacher',l_title,'+359000000099','demo.teacher@university.example',
  'Demo modelling',1,'Demo databases',2,l_teacher,l_d1,l_d2,p_specialty=>l_specialty);
 student_ins('DEMO-LESSON','Demo',null,'Student',l_specialty,l_year,'demo.student@university.example',
  l_d1,4,date '2026-06-10',l_d2,5,date '2026-06-11');
 student_upd('DEMO-LESSON','Demo',null,'Student',l_specialty,l_year,'updated.student@university.example');
 teacher_upd(l_teacher,'Demo',null,'Teacher',l_title,'+359000000098','updated.teacher@university.example');
 discipline_ins('Demo SQL',3,l_teacher,l_d3,p_specialty=>l_specialty);
 discipline_upd(l_d3,'Demo SQL and PL/SQL');
 grade_ins('DEMO-LESSON',l_d3,6,date '2026-06-12');
 grade_upd('DEMO-LESSON',l_d1,5,date '2026-06-13');
 dbms_output.put_line('EXPLICIT OPEN/FETCH/CLOSE CURSOR:');
 academic_report('DEMO-LESSON');
 dbms_output.put_line('FOR CURSOR - TEACHER DISCIPLINES:');
 teacher_disciplines('updated.teacher@university.example');
 dbms_output.put_line('LIKE CURSOR - STUDENT KEYWORD:');
 find_student('Demo');
 dbms_output.put_line('LIKE CURSOR - DISCIPLINE KEYWORD:');
 find_discipline('PL/SQL');
 rollback to lesson_demo;
exception when others then rollback to lesson_demo;raise;
end;
/
prompt LESSON_DEMO_ROLLED_BACK

prompt SEEDED ACADEMIC REPORT - EXPLICIT CURSOR
begin academic_report('00010001'); end;
/
prompt CYRILLIC KEYWORD SEARCH
begin find_student(unistr('\0410\043b\0435\043a\0441\0430\043d\0434\044a\0440')); end;
/
begin find_discipline(unistr('\0431\0430\0437\0438')); end;
/


declare n number;l_label study_years.year_label%type;
begin
 select count(*) into n from study_years where study_year_no=1 and year_label='TX_CHECK_8';
 if n<>1 then raise_application_error(-20398,'Demo lost earlier pending work: 11_lesson_demo.sql/success');end if;
 dbms_output.put_line('TX_PASS|11_lesson_demo.sql|success|earlier_pending_work_kept');
 rollback to transaction_case_start;
 select year_label into l_label from study_years where study_year_no=1;
 if l_label<>:tx_previous_label then raise_application_error(-20398,'Demo committed the caller transaction: 11_lesson_demo.sql/success');end if;
 dbms_output.put_line('TX_PASS|11_lesson_demo.sql|success|not_committed_and_restored');
exception when others then rollback to transaction_suite_start;raise;
end;
/


prompt TRANSACTION_CASE|11_lesson_demo.sql|injected_failure
savepoint transaction_case_start;
begin
 select year_label into :tx_previous_label from study_years where study_year_no=1;
 update study_years set year_label='TX_CHECK_9' where study_year_no=1;
end;
/

set define off
set serveroutput on
whenever sqlerror continue none
prompt LESSON DEMONSTRATION: changes will be rolled back

declare
 l_teacher number; l_d1 number; l_d2 number; l_d3 number;
 l_title number; l_specialty number; l_year number;
begin
 savepoint lesson_demo;
 raise_application_error(-20399,'Injected demo failure');

 select min(title_id) into l_title from academic_titles;
 select min(specialty_id) into l_specialty from specialties;
 select min(study_year_no) into l_year from study_years;
 teacher_ins('Demo',null,'Teacher',l_title,'+359000000099','demo.teacher@university.example',
  'Demo modelling',1,'Demo databases',2,l_teacher,l_d1,l_d2,p_specialty=>l_specialty);
 student_ins('DEMO-LESSON','Demo',null,'Student',l_specialty,l_year,'demo.student@university.example',
  l_d1,4,date '2026-06-10',l_d2,5,date '2026-06-11');
 student_upd('DEMO-LESSON','Demo',null,'Student',l_specialty,l_year,'updated.student@university.example');
 teacher_upd(l_teacher,'Demo',null,'Teacher',l_title,'+359000000098','updated.teacher@university.example');
 discipline_ins('Demo SQL',3,l_teacher,l_d3,p_specialty=>l_specialty);
 discipline_upd(l_d3,'Demo SQL and PL/SQL');
 grade_ins('DEMO-LESSON',l_d3,6,date '2026-06-12');
 grade_upd('DEMO-LESSON',l_d1,5,date '2026-06-13');
 dbms_output.put_line('EXPLICIT OPEN/FETCH/CLOSE CURSOR:');
 academic_report('DEMO-LESSON');
 dbms_output.put_line('FOR CURSOR - TEACHER DISCIPLINES:');
 teacher_disciplines('updated.teacher@university.example');
 dbms_output.put_line('LIKE CURSOR - STUDENT KEYWORD:');
 find_student('Demo');
 dbms_output.put_line('LIKE CURSOR - DISCIPLINE KEYWORD:');
 find_discipline('PL/SQL');
 rollback to lesson_demo;
exception when others then rollback to lesson_demo;raise;
end;
/
prompt LESSON_DEMO_ROLLED_BACK

prompt SEEDED ACADEMIC REPORT - EXPLICIT CURSOR
begin academic_report('00010001'); end;
/
prompt CYRILLIC KEYWORD SEARCH
begin find_student(unistr('\0410\043b\0435\043a\0441\0430\043d\0434\044a\0440')); end;
/
begin find_discipline(unistr('\0431\0430\0437\0438')); end;
/


declare n number;l_label study_years.year_label%type;
begin
 select count(*) into n from study_years where study_year_no=1 and year_label='TX_CHECK_9';
 if n<>1 then raise_application_error(-20398,'Demo lost earlier pending work: 11_lesson_demo.sql/injected_failure');end if;
 dbms_output.put_line('TX_PASS|11_lesson_demo.sql|injected_failure|earlier_pending_work_kept');
 rollback to transaction_case_start;
 select year_label into l_label from study_years where study_year_no=1;
 if l_label<>:tx_previous_label then raise_application_error(-20398,'Demo committed the caller transaction: 11_lesson_demo.sql/injected_failure');end if;
 dbms_output.put_line('TX_PASS|11_lesson_demo.sql|injected_failure|not_committed_and_restored');
exception when others then rollback to transaction_suite_start;raise;
end;
/


prompt TRANSACTION_CASE|12_lesson_validation.sql|success
savepoint transaction_case_start;
begin
 select year_label into :tx_previous_label from study_years where study_year_no=1;
 update study_years set year_label='TX_CHECK_10' where study_year_no=1;
end;
/

set define off
set serveroutput on size unlimited
whenever sqlerror continue none
declare
 l_passed pls_integer:=0; l_count number; l_value number; l_error number;
 l_teacher number; l_d1 number; l_d2 number; l_d3 number; l_lookup number;
 l_title number; l_specialty number; l_year number; l_date date;
 l_lines dbms_output.chararr; l_linecount integer; l_text varchar2(32767);
 procedure assert_true(p_value boolean,p_name varchar2) is
 begin
  if p_value is null or not p_value then raise_application_error(-20998,'FAIL: '||p_name); end if;
  l_passed:=l_passed+1; dbms_output.put_line('PASS '||l_passed||': '||p_name);
 end;
 procedure expect_error(p_sql varchar2,p_code number,p_name varchar2) is
  l_actual number:=0;
 begin
  begin execute immediate p_sql; exception when others then l_actual:=sqlcode; end;
  assert_true(l_actual=p_code,p_name||' (expected '||p_code||', actual '||l_actual||')');
 end;
 procedure capture_output is
 begin
  l_linecount:=1000; l_text:=null;
  dbms_output.get_lines(l_lines,l_linecount);
  for i in 1..l_linecount loop
   l_text:=l_text||l_lines(i)||chr(10);
  end loop;
  for i in 1..l_linecount loop dbms_output.put_line(l_lines(i)); end loop;
 end;
begin
 savepoint suite_12;
 if user<>'UNIVERSITY_PROJECT' then raise_application_error(-20000,'Use UNIVERSITY_PROJECT.'); end if;
 select count(*) into l_count from user_objects where object_type='PROCEDURE' and status='VALID'
 and object_name in ('STUDENT_INS','STUDENT_UPD','TEACHER_INS','TEACHER_UPD','DISCIPLINE_INS','DISCIPLINE_UPD',
 'GRADE_INS','GRADE_UPD','ACADEMIC_REPORT','FIND_STUDENT','FIND_DISCIPLINE','TEACHER_DISCIPLINES',
 'DISCIPLINE_TEACHER_INS','DISCIPLINE_TEACHER_DEL');
 assert_true(l_count=14,'Fourteen standalone procedures VALID');
 select count(*) into l_count from user_triggers
 where trigger_name='GRADES_AFTER_INSERT' and trigger_type='AFTER EACH ROW' and status='ENABLED';
 assert_true(l_count=1,'AFTER INSERT row trigger enabled');
 select min(title_id) into l_title from academic_titles;
 select min(specialty_id) into l_specialty from specialties;
 select min(study_year_no) into l_year from study_years;

 insert into specialties(specialty_name) values('LESSON lookup') returning specialty_id into l_lookup;
 assert_true(l_lookup is not null and l_lookup>0,'BEFORE INSERT sequence trigger supplies lookup ID');

 teacher_ins('LESSON',null,'Teacher',l_title,'+359000000099','lesson.teacher@university.example',
 'LESSON discipline 1',1,'LESSON discipline 2',2,l_teacher,l_d1,l_d2,p_specialty=>l_specialty);
 select count(*) into l_count from discipline_teachers where teacher_id=l_teacher;
 assert_true(l_count=2 and l_d1<>l_d2,'TEACHER_INS creates two distinct disciplines atomically');
 teacher_upd(l_teacher,'LESSON',null,'Updated',l_title,'+359000000098','updated.teacher@university.example');
 select count(*) into l_count from teachers where teacher_id=l_teacher and last_name='Updated' and phone='+359000000098';
 assert_true(l_count=1,'TEACHER_UPD changes contact data');

 student_ins('LESSON-STUDENT','LESSON',null,'Student',l_specialty,l_year,'lesson.student@university.example',
 l_d1,4,date '2026-06-10',l_d2,5,date '2026-06-11');
 select count(*) into l_count from grades where faculty_number='LESSON-STUDENT';
 assert_true(l_count=2,'STUDENT_INS creates student and two grades');
 capture_output;
 assert_true(instr(l_text,'AFTER INSERT: student=LESSON-STUDENT')>0,'AFTER trigger reports actual inserted grades');
 student_upd('LESSON-STUDENT','LESSON',null,'Updated',l_specialty,l_year,'updated.student@university.example');
 select count(*) into l_count from students where faculty_number='LESSON-STUDENT' and last_name='Updated'
 and email='updated.student@university.example';
 assert_true(l_count=1,'STUDENT_UPD corrects names and email');

 discipline_ins('LESSON discipline 3',3,l_teacher,l_d3,p_specialty=>l_specialty);
 select count(*) into l_count from discipline_teachers where teacher_id=l_teacher;
 assert_true(l_count=3,'DISCIPLINE_INS adds a discipline');
 discipline_upd(l_d3,'LESSON updated discipline');
 university_api.update_curriculum(university_api.curriculum_for('LESSON-STUDENT',l_d3),4);
 select count(*) into l_count from disciplines d join curriculum c on c.discipline_id=d.discipline_id where d.discipline_id=l_d3 and c.semester_no=4
 and discipline_name='LESSON updated discipline';
 assert_true(l_count=1,'DISCIPLINE_UPD changes name and semester');

 grade_ins('LESSON-STUDENT',l_d3,6,date '2026-06-12');
 select count(*) into l_count from grades where faculty_number='LESSON-STUDENT';
 assert_true(l_count=3,'GRADE_INS adds one new student-discipline pair');
 grade_upd('LESSON-STUDENT',l_d3,5,date '2026-06-13');
 select grade_value,grade_date into l_value,l_date from grades
 where faculty_number='LESSON-STUDENT' and curriculum_id=university_api.curriculum_for('LESSON-STUDENT',l_d3);
 assert_true(l_value=5 and l_date=date '2026-06-13','GRADE_UPD corrects existing value and date');
 expect_error('begin grade_ins(''LESSON-STUDENT'','||l_d3||',2,date ''2026-06-14''); end;',
 -20061,'GRADE_INS refuses duplicate pair');
 select grade_value into l_value from grades where faculty_number='LESSON-STUDENT' and curriculum_id=university_api.curriculum_for('LESSON-STUDENT',l_d3);
 assert_true(l_value=5,'Refused INSERT does not overwrite grade');
 expect_error('begin grade_upd(''LESSON-STUDENT'',999999,4,date ''2026-06-14''); end;',
 -20141,'GRADE_UPD refuses absent curriculum');
 expect_error('begin grade_upd(''LESSON-STUDENT'','||l_d3||',2.5,date ''2026-06-14''); end;',
 -2291,'Standalone procedure rejects fractional grade');
 expect_error('begin grade_upd(''LESSON-STUDENT'','||l_d3||',5,null); end;',
 -1407,'Standalone procedure rejects NULL grade date');
 select grade_value,grade_date into l_value,l_date from grades
 where faculty_number='LESSON-STUDENT' and curriculum_id=university_api.curriculum_for('LESSON-STUDENT',l_d3);
 assert_true(l_value=5 and l_date=date '2026-06-13','Failed UPDATE restores previous value and date');

 expect_error('begin student_ins(''LESSON-DUP'',''LESSON'',null,''Student'','||l_specialty||','||l_year||
 ',''lesson.dup@university.example'','||l_d1||',4,date ''2026-06-10'','||l_d1||',5,date ''2026-06-11''); end;',
 -1,'STUDENT_INS rejects repeated discipline atomically');
 select count(*) into l_count from students where faculty_number='LESSON-DUP';
 assert_true(l_count=0,'Failed student insertion leaves no partial student');
 expect_error('begin academic_report(''LESSON-MISSING''); end;',-20043,'Explicit cursor reports missing student');
 academic_report('LESSON-STUDENT'); capture_output;
 assert_true(instr(l_text,'Student: LESSON-STUDENT LESSON Updated')>0 and instr(l_text,'Average: 4.67')>0,
 'OPEN/FETCH/CLOSE cursor prints ordered academic report and average');
 teacher_disciplines('updated.teacher@university.example'); capture_output;
 assert_true(instr(l_text,'LESSON updated discipline | semester 4')>0,'FOR cursor lists teacher disciplines');
 find_student(unistr('\0410\043b\0435\043a\0441\0430\043d\0434\044a\0440')); capture_output;
 assert_true(instr(l_text,'00010001')>0 and instr(l_text,'Student matches: 1')>0,'LIKE cursor finds Cyrillic student keyword');
 find_student('%'); capture_output;
 assert_true(instr(l_text,'Student matches: 0')>0,'LIKE cursor treats percent as literal text');
 find_discipline('LESSON updated'); capture_output;
 assert_true(instr(l_text,'Discipline matches: 1')>0,'LIKE cursor finds discipline keyword');
 expect_error('begin teacher_disciplines(''missing@university.example''); end;',-20045,'Teacher cursor rejects missing teacher');
 university_api.validate_rules;
 assert_true(not university_api.write_allowed,'Write guard inactive after successful and failed procedures');

 rollback to suite_12;
 select count(*) into l_count from students; assert_true(l_count=20,'ROLLBACK restores twenty seed students');
 select count(*) into l_count from teachers; assert_true(l_count=6,'ROLLBACK restores six seed teachers');
 select count(*) into l_count from disciplines; assert_true(l_count=15,'ROLLBACK restores fifteen seed disciplines');
 select count(*) into l_count from grades; assert_true(l_count=64,'ROLLBACK restores sixty-four seed grades');
 select count(*) into l_count from specialties; assert_true(l_count=5,'ROLLBACK removes temporary lookup');
 select count(*) into l_count from user_errors; assert_true(l_count=0,'No Oracle compilation errors');
 dbms_output.put_line('LESSON_VALIDATION_PASSED: '||l_passed||' checks');
exception when others then rollback to suite_12; raise;
end;
/


declare n number;l_label study_years.year_label%type;
begin
 select count(*) into n from study_years where study_year_no=1 and year_label='TX_CHECK_10';
 if n<>1 then raise_application_error(-20398,'Demo lost earlier pending work: 12_lesson_validation.sql/success');end if;
 dbms_output.put_line('TX_PASS|12_lesson_validation.sql|success|earlier_pending_work_kept');
 rollback to transaction_case_start;
 select year_label into l_label from study_years where study_year_no=1;
 if l_label<>:tx_previous_label then raise_application_error(-20398,'Demo committed the caller transaction: 12_lesson_validation.sql/success');end if;
 dbms_output.put_line('TX_PASS|12_lesson_validation.sql|success|not_committed_and_restored');
exception when others then rollback to transaction_suite_start;raise;
end;
/


prompt TRANSACTION_CASE|12_lesson_validation.sql|injected_failure
savepoint transaction_case_start;
begin
 select year_label into :tx_previous_label from study_years where study_year_no=1;
 update study_years set year_label='TX_CHECK_11' where study_year_no=1;
end;
/

set define off
set serveroutput on size unlimited
whenever sqlerror continue none
declare
 l_passed pls_integer:=0; l_count number; l_value number; l_error number;
 l_teacher number; l_d1 number; l_d2 number; l_d3 number; l_lookup number;
 l_title number; l_specialty number; l_year number; l_date date;
 l_lines dbms_output.chararr; l_linecount integer; l_text varchar2(32767);
 procedure assert_true(p_value boolean,p_name varchar2) is
 begin
  if p_value is null or not p_value then raise_application_error(-20998,'FAIL: '||p_name); end if;
  l_passed:=l_passed+1; dbms_output.put_line('PASS '||l_passed||': '||p_name);
 end;
 procedure expect_error(p_sql varchar2,p_code number,p_name varchar2) is
  l_actual number:=0;
 begin
  begin execute immediate p_sql; exception when others then l_actual:=sqlcode; end;
  assert_true(l_actual=p_code,p_name||' (expected '||p_code||', actual '||l_actual||')');
 end;
 procedure capture_output is
 begin
  l_linecount:=1000; l_text:=null;
  dbms_output.get_lines(l_lines,l_linecount);
  for i in 1..l_linecount loop
   l_text:=l_text||l_lines(i)||chr(10);
  end loop;
  for i in 1..l_linecount loop dbms_output.put_line(l_lines(i)); end loop;
 end;
begin
 savepoint suite_12;
 raise_application_error(-20399,'Injected demo failure');

 if user<>'UNIVERSITY_PROJECT' then raise_application_error(-20000,'Use UNIVERSITY_PROJECT.'); end if;
 select count(*) into l_count from user_objects where object_type='PROCEDURE' and status='VALID'
 and object_name in ('STUDENT_INS','STUDENT_UPD','TEACHER_INS','TEACHER_UPD','DISCIPLINE_INS','DISCIPLINE_UPD',
 'GRADE_INS','GRADE_UPD','ACADEMIC_REPORT','FIND_STUDENT','FIND_DISCIPLINE','TEACHER_DISCIPLINES',
 'DISCIPLINE_TEACHER_INS','DISCIPLINE_TEACHER_DEL');
 assert_true(l_count=14,'Fourteen standalone procedures VALID');
 select count(*) into l_count from user_triggers
 where trigger_name='GRADES_AFTER_INSERT' and trigger_type='AFTER EACH ROW' and status='ENABLED';
 assert_true(l_count=1,'AFTER INSERT row trigger enabled');
 select min(title_id) into l_title from academic_titles;
 select min(specialty_id) into l_specialty from specialties;
 select min(study_year_no) into l_year from study_years;

 insert into specialties(specialty_name) values('LESSON lookup') returning specialty_id into l_lookup;
 assert_true(l_lookup is not null and l_lookup>0,'BEFORE INSERT sequence trigger supplies lookup ID');

 teacher_ins('LESSON',null,'Teacher',l_title,'+359000000099','lesson.teacher@university.example',
 'LESSON discipline 1',1,'LESSON discipline 2',2,l_teacher,l_d1,l_d2,p_specialty=>l_specialty);
 select count(*) into l_count from discipline_teachers where teacher_id=l_teacher;
 assert_true(l_count=2 and l_d1<>l_d2,'TEACHER_INS creates two distinct disciplines atomically');
 teacher_upd(l_teacher,'LESSON',null,'Updated',l_title,'+359000000098','updated.teacher@university.example');
 select count(*) into l_count from teachers where teacher_id=l_teacher and last_name='Updated' and phone='+359000000098';
 assert_true(l_count=1,'TEACHER_UPD changes contact data');

 student_ins('LESSON-STUDENT','LESSON',null,'Student',l_specialty,l_year,'lesson.student@university.example',
 l_d1,4,date '2026-06-10',l_d2,5,date '2026-06-11');
 select count(*) into l_count from grades where faculty_number='LESSON-STUDENT';
 assert_true(l_count=2,'STUDENT_INS creates student and two grades');
 capture_output;
 assert_true(instr(l_text,'AFTER INSERT: student=LESSON-STUDENT')>0,'AFTER trigger reports actual inserted grades');
 student_upd('LESSON-STUDENT','LESSON',null,'Updated',l_specialty,l_year,'updated.student@university.example');
 select count(*) into l_count from students where faculty_number='LESSON-STUDENT' and last_name='Updated'
 and email='updated.student@university.example';
 assert_true(l_count=1,'STUDENT_UPD corrects names and email');

 discipline_ins('LESSON discipline 3',3,l_teacher,l_d3,p_specialty=>l_specialty);
 select count(*) into l_count from discipline_teachers where teacher_id=l_teacher;
 assert_true(l_count=3,'DISCIPLINE_INS adds a discipline');
 discipline_upd(l_d3,'LESSON updated discipline');
 university_api.update_curriculum(university_api.curriculum_for('LESSON-STUDENT',l_d3),4);
 select count(*) into l_count from disciplines d join curriculum c on c.discipline_id=d.discipline_id where d.discipline_id=l_d3 and c.semester_no=4
 and discipline_name='LESSON updated discipline';
 assert_true(l_count=1,'DISCIPLINE_UPD changes name and semester');

 grade_ins('LESSON-STUDENT',l_d3,6,date '2026-06-12');
 select count(*) into l_count from grades where faculty_number='LESSON-STUDENT';
 assert_true(l_count=3,'GRADE_INS adds one new student-discipline pair');
 grade_upd('LESSON-STUDENT',l_d3,5,date '2026-06-13');
 select grade_value,grade_date into l_value,l_date from grades
 where faculty_number='LESSON-STUDENT' and curriculum_id=university_api.curriculum_for('LESSON-STUDENT',l_d3);
 assert_true(l_value=5 and l_date=date '2026-06-13','GRADE_UPD corrects existing value and date');
 expect_error('begin grade_ins(''LESSON-STUDENT'','||l_d3||',2,date ''2026-06-14''); end;',
 -20061,'GRADE_INS refuses duplicate pair');
 select grade_value into l_value from grades where faculty_number='LESSON-STUDENT' and curriculum_id=university_api.curriculum_for('LESSON-STUDENT',l_d3);
 assert_true(l_value=5,'Refused INSERT does not overwrite grade');
 expect_error('begin grade_upd(''LESSON-STUDENT'',999999,4,date ''2026-06-14''); end;',
 -20141,'GRADE_UPD refuses absent curriculum');
 expect_error('begin grade_upd(''LESSON-STUDENT'','||l_d3||',2.5,date ''2026-06-14''); end;',
 -2291,'Standalone procedure rejects fractional grade');
 expect_error('begin grade_upd(''LESSON-STUDENT'','||l_d3||',5,null); end;',
 -1407,'Standalone procedure rejects NULL grade date');
 select grade_value,grade_date into l_value,l_date from grades
 where faculty_number='LESSON-STUDENT' and curriculum_id=university_api.curriculum_for('LESSON-STUDENT',l_d3);
 assert_true(l_value=5 and l_date=date '2026-06-13','Failed UPDATE restores previous value and date');

 expect_error('begin student_ins(''LESSON-DUP'',''LESSON'',null,''Student'','||l_specialty||','||l_year||
 ',''lesson.dup@university.example'','||l_d1||',4,date ''2026-06-10'','||l_d1||',5,date ''2026-06-11''); end;',
 -1,'STUDENT_INS rejects repeated discipline atomically');
 select count(*) into l_count from students where faculty_number='LESSON-DUP';
 assert_true(l_count=0,'Failed student insertion leaves no partial student');
 expect_error('begin academic_report(''LESSON-MISSING''); end;',-20043,'Explicit cursor reports missing student');
 academic_report('LESSON-STUDENT'); capture_output;
 assert_true(instr(l_text,'Student: LESSON-STUDENT LESSON Updated')>0 and instr(l_text,'Average: 4.67')>0,
 'OPEN/FETCH/CLOSE cursor prints ordered academic report and average');
 teacher_disciplines('updated.teacher@university.example'); capture_output;
 assert_true(instr(l_text,'LESSON updated discipline | semester 4')>0,'FOR cursor lists teacher disciplines');
 find_student(unistr('\0410\043b\0435\043a\0441\0430\043d\0434\044a\0440')); capture_output;
 assert_true(instr(l_text,'00010001')>0 and instr(l_text,'Student matches: 1')>0,'LIKE cursor finds Cyrillic student keyword');
 find_student('%'); capture_output;
 assert_true(instr(l_text,'Student matches: 0')>0,'LIKE cursor treats percent as literal text');
 find_discipline('LESSON updated'); capture_output;
 assert_true(instr(l_text,'Discipline matches: 1')>0,'LIKE cursor finds discipline keyword');
 expect_error('begin teacher_disciplines(''missing@university.example''); end;',-20045,'Teacher cursor rejects missing teacher');
 university_api.validate_rules;
 assert_true(not university_api.write_allowed,'Write guard inactive after successful and failed procedures');

 rollback to suite_12;
 select count(*) into l_count from students; assert_true(l_count=20,'ROLLBACK restores twenty seed students');
 select count(*) into l_count from teachers; assert_true(l_count=6,'ROLLBACK restores six seed teachers');
 select count(*) into l_count from disciplines; assert_true(l_count=15,'ROLLBACK restores fifteen seed disciplines');
 select count(*) into l_count from grades; assert_true(l_count=64,'ROLLBACK restores sixty-four seed grades');
 select count(*) into l_count from specialties; assert_true(l_count=5,'ROLLBACK removes temporary lookup');
 select count(*) into l_count from user_errors; assert_true(l_count=0,'No Oracle compilation errors');
 dbms_output.put_line('LESSON_VALIDATION_PASSED: '||l_passed||' checks');
exception when others then rollback to suite_12; raise;
end;
/


declare n number;l_label study_years.year_label%type;
begin
 select count(*) into n from study_years where study_year_no=1 and year_label='TX_CHECK_11';
 if n<>1 then raise_application_error(-20398,'Demo lost earlier pending work: 12_lesson_validation.sql/injected_failure');end if;
 dbms_output.put_line('TX_PASS|12_lesson_validation.sql|injected_failure|earlier_pending_work_kept');
 rollback to transaction_case_start;
 select year_label into l_label from study_years where study_year_no=1;
 if l_label<>:tx_previous_label then raise_application_error(-20398,'Demo committed the caller transaction: 12_lesson_validation.sql/injected_failure');end if;
 dbms_output.put_line('TX_PASS|12_lesson_validation.sql|injected_failure|not_committed_and_restored');
exception when others then rollback to transaction_suite_start;raise;
end;
/


prompt TRANSACTION_CASE|16_many_teachers_validation.sql|success
savepoint transaction_case_start;
begin
 select year_label into :tx_previous_label from study_years where study_year_no=1;
 update study_years set year_label='TX_CHECK_12' where study_year_no=1;
end;
/

set define off
set serveroutput on size unlimited
whenever sqlerror continue none

declare
 n number; v number; math_id number; alg_id number; os_id number;
 teacher1 number; teacher2 number; teacher3 number; teacher6 number; new_teacher number;
 passed pls_integer:=0;
 procedure ok(test boolean,label varchar2) is
 begin
  if test is null or not test then raise_application_error(-20997,'FAIL: '||label); end if;
  passed:=passed+1;dbms_output.put_line('PASS '||passed||': '||label);
 end;
 procedure err(statement varchar2,wanted number,label varchar2) is actual number:=0;
 begin
  begin execute immediate statement; exception when others then actual:=sqlcode; end;
  ok(actual=wanted,label||' (expected '||wanted||', actual '||actual||')');
 end;
begin
 savepoint suite_16;
 if user<>'UNIVERSITY_PROJECT' then raise_application_error(-20000,'Use UNIVERSITY_PROJECT.'); end if;
 select count(*) into n from discipline_teachers;ok(n=54,'Fifty-four specialty-scoped teaching assignments');
 select count(*) into n from user_tab_columns where table_name='DISCIPLINES' and column_name='TEACHER_ID';
 ok(n=0,'Discipline no longer contains a single-teacher column');
 select count(*) into n from user_cons_columns
 where constraint_name='DISCIPLINE_TEACHERS_PK' and ((column_name='CURRICULUM_ID' and position=1) or (column_name='TEACHER_ID' and position=2));
 ok(n=2,'Composite assignment PK has ordered curriculum and teacher columns');
 select count(*) into n from (select curriculum_id from discipline_teachers group by curriculum_id having count(*)>1);
 ok(n=8,'Eight curriculum entries have multiple teachers');
 select count(*) into n from curriculum d where not exists(select 1 from discipline_teachers dt where dt.curriculum_id=d.curriculum_id);
 ok(n=0,'Every curriculum entry has at least one teacher');
 select count(*) into n from teachers t where (select count(distinct c.discipline_id) from discipline_teachers dt join curriculum c on c.curriculum_id=dt.curriculum_id where dt.teacher_id=t.teacher_id)<2;
 ok(n=0,'Every teacher leads at least two distinct disciplines');
 select min(discipline_id) into math_id from disciplines where discipline_name=unistr('\041c\0430\0442\0435\043c\0430\0442\0438\043a\0430');
 select min(discipline_id) into alg_id from disciplines where discipline_name=unistr('\0410\043b\0433\043e\0440\0438\0442\043c\0438');
 select min(discipline_id) into os_id from disciplines where discipline_name=unistr('\041e\043f\0435\0440\0430\0446\0438\043e\043d\043d\0438 \0441\0438\0441\0442\0435\043c\0438');
 select teacher_id into teacher1 from teachers where email='teacher1@university.example';
 select teacher_id into teacher2 from teachers where email='teacher2@university.example';
 select teacher_id into teacher3 from teachers where email='teacher3@university.example';
 select teacher_id into teacher6 from teachers where email='teacher6@university.example';
 select average_grade into v from v_student_averages where faculty_number='00010001';ok(v=6,'Student average remains six');
 select count(*) into n from v_academic_report where faculty_number='00010001';ok(n=4,'Academic report has one row per grade');
 select count(*) into n from v_academic_report where faculty_number='00010001' and discipline_id=math_id
 and teacher_count=2 and dbms_lob.instr(teacher_name,unistr('\041f\0435\0442\044a\0440'))>0
 and dbms_lob.instr(teacher_name,unistr('\041c\0430\0440\0438\044f'))>0;
 ok(n=1,'Academic row lists both teachers without repeating the grade');
 select count(*) into n from v_failed_exams where discipline_id=math_id;ok(n=2,'Failed students are not duplicated by teachers');
 select sum(discipline_count) into v from v_teacher_ranking;ok(v=18,'Teacher ranking counts distinct catalogue courses per teacher');
 err('begin university_api.assign_teacher('||math_id||','||teacher1||',p_specialty=>1); end;',-1,'Duplicate assignment is rejected');
 select count(*) into n from discipline_teachers;ok(n=54,'Duplicate refusal preserves all assignments');
 err('insert into discipline_teachers(curriculum_id,teacher_id) values('||math_id||','||teacher6||')',-20020,'Direct assignment INSERT guarded');
 err('update discipline_teachers set teacher_id=teacher_id where curriculum_id='||math_id,-20020,'Direct assignment UPDATE guarded');
 err('delete from discipline_teachers where curriculum_id='||math_id,-20020,'Direct assignment DELETE guarded');
 err('begin university_api.assign_teacher('||math_id||',999999,p_specialty=>1); end;',-2291,'Missing teacher rejected');
 err('begin university_api.assign_teacher(999999,'||teacher1||',p_specialty=>1); end;',-2291,'Missing discipline rejected');
 err('begin university_api.unassign_teacher(999999,'||teacher1||',p_specialty=>1); end;',-20072,'Missing assignment reported');
 university_api.unassign_teacher(math_id,teacher2,p_specialty=>1);
 select count(*) into n from discipline_teachers where curriculum_id=(select min(curriculum_id) from curriculum where discipline_id=math_id);ok(n=1,'Second teacher can be removed while minima hold');
 select count(*) into n from v_academic_report where faculty_number='00010001' and average_grade=6;ok(n=4,'Changing teacher list preserves transcript grain and average');
 err('begin university_api.unassign_teacher('||math_id||','||teacher1||',p_specialty=>1); end;',-2292,'Assignment referenced by grades cannot be removed');
 select count(*) into n from discipline_teachers where curriculum_id=(select min(curriculum_id) from curriculum where discipline_id=math_id) and teacher_id=teacher1;ok(n=1,'Last-teacher rejection restores assignment');
 err('begin university_api.unassign_teacher('||os_id||','||teacher3||',p_specialty=>1); end;',-2292,'Grading teacher assignment is protected by FK');
 err('begin university_api.replace_teacher('||os_id||','||teacher3||','||teacher1||',p_specialty=>1); end;',-2292,'Referenced replacement rolls back atomically');
 select count(*) into n from discipline_teachers where curriculum_id=(select min(curriculum_id) from curriculum where discipline_id=os_id) and teacher_id=teacher3;ok(n=1,'Rejected replacement preserves original teacher');
 discipline_teacher_ins(math_id,teacher6);
 select count(*) into n from discipline_teachers where curriculum_id=(select min(curriculum_id) from curriculum where discipline_id=math_id) and teacher_id=teacher6;ok(n=1,'Standalone assignment INSERT succeeds');
 discipline_teacher_del(math_id,teacher6);
 select count(*) into n from discipline_teachers where curriculum_id=(select min(curriculum_id) from curriculum where discipline_id=math_id) and teacher_id=teacher6;ok(n=0,'Standalone assignment DELETE succeeds');
 university_api.create_teacher_for_disciplines('MANY &',null,'Teacher',1,'+359000000077',
 'many.teacher@university.example',sys.odcinumberlist(math_id,alg_id),new_teacher,p_specialty=>1);
 select count(*) into n from discipline_teachers where teacher_id=new_teacher;ok(n=2,'New teacher can join two existing disciplines');
 select count(*) into n from disciplines;ok(n=15,'Joining existing disciplines creates no duplicate disciplines');
 select count(*) into n from v_academic_report where faculty_number='00010001' and discipline_id=math_id
 and dbms_lob.instr(teacher_name,'MANY & Teacher')>0;
 ok(n=1,'CLOB teacher aggregation preserves ampersand text');
 err('declare t number; begin university_api.create_teacher_for_disciplines(''Dup'',null,''Teacher'',1,''+3590'',''dup@university.example'',sys.odcinumberlist('||math_id||','||math_id||'),t,p_specialty=>1); end;',-1,'Repeated discipline in new teacher bundle rejected');
 select count(*) into n from teachers where email='dup@university.example';ok(n=0,'Failed bundle leaves no partial teacher');
 err('declare t number; begin university_api.create_teacher_for_disciplines(''One'',null,''Teacher'',1,''+3590'',''one@university.example'',sys.odcinumberlist('||math_id||'),t,p_specialty=>1); end;',-20030,'Existing-discipline bundle needs at least two');
 err('declare t number; ids sys.odcinumberlist; begin university_api.create_teacher_for_disciplines(''Null'',null,''Teacher'',1,''+3590'',''null@university.example'',ids,t,p_specialty=>1); end;',-20030,'NULL discipline list rejected');
 err('declare t number; begin university_api.create_teacher_for_disciplines(''Missing'',null,''Teacher'',1,''+3590'',''missing@university.example'',sys.odcinumberlist('||math_id||',999999),t,p_specialty=>1); end;',-2291,'Missing discipline rolls back teacher bundle');
 err('begin university_api.unassign_teacher('||math_id||','||new_teacher||',p_specialty=>1); end;',-20041,'New teacher minimum remains enforced');
 university_api.update_discipline(math_id,'MANY renamed mathematics');
 select count(*) into n from discipline_teachers where curriculum_id=(select min(curriculum_id) from curriculum where discipline_id=math_id);ok(n=2,'Discipline metadata update preserves all its teachers');
 -- More than 4000 characters verifies genuine CLOB aggregation rather than LISTAGG truncation.
 for i in 1..40 loop
  university_api.create_teacher_for_disciplines(rpad('Stress'||i,60,'X'),null,rpad('Teacher',60,'Y'),1,
   '+359000000088','stress'||i||'@university.example',sys.odcinumberlist(math_id,alg_id),new_teacher,p_specialty=>1);
 end loop;
 select count(*) into n from v_discipline_teachers where curriculum_id=(select min(curriculum_id) from curriculum where discipline_id=math_id) and dbms_lob.getlength(teacher_name)>4000;
 ok(n=1,'Teacher list safely exceeds VARCHAR2/LISTAGG limit');
 select count(*) into n from v_academic_report where faculty_number='00010001' and average_grade=6;
 ok(n=4,'Many teachers still leave four academic rows and average six');
 university_api.validate_rules;ok(not university_api.write_allowed,'Write guard reset after successes and failures');
 rollback to suite_16;
 select count(*) into n from discipline_teachers;ok(n=54,'Rollback restores fifty-four assignments');
 select count(*) into n from teachers;ok(n=6,'Rollback restores six teachers');
 select count(*) into n from disciplines;ok(n=15,'Rollback restores fifteen disciplines');
 select count(*) into n from grades;ok(n=64,'Rollback preserves sixty-four grades');
 select count(*) into n from students;ok(n=20,'Rollback preserves twenty students');
 select count(*) into n from user_errors;ok(n=0,'No compilation errors');
 dbms_output.put_line('MANY_TEACHERS_VALIDATION_PASSED: '||passed||' checks');
exception when others then rollback to suite_16;raise;
end;
/


declare n number;l_label study_years.year_label%type;
begin
 select count(*) into n from study_years where study_year_no=1 and year_label='TX_CHECK_12';
 if n<>1 then raise_application_error(-20398,'Demo lost earlier pending work: 16_many_teachers_validation.sql/success');end if;
 dbms_output.put_line('TX_PASS|16_many_teachers_validation.sql|success|earlier_pending_work_kept');
 rollback to transaction_case_start;
 select year_label into l_label from study_years where study_year_no=1;
 if l_label<>:tx_previous_label then raise_application_error(-20398,'Demo committed the caller transaction: 16_many_teachers_validation.sql/success');end if;
 dbms_output.put_line('TX_PASS|16_many_teachers_validation.sql|success|not_committed_and_restored');
exception when others then rollback to transaction_suite_start;raise;
end;
/


prompt TRANSACTION_CASE|16_many_teachers_validation.sql|injected_failure
savepoint transaction_case_start;
begin
 select year_label into :tx_previous_label from study_years where study_year_no=1;
 update study_years set year_label='TX_CHECK_13' where study_year_no=1;
end;
/

set define off
set serveroutput on size unlimited
whenever sqlerror continue none

declare
 n number; v number; math_id number; alg_id number; os_id number;
 teacher1 number; teacher2 number; teacher3 number; teacher6 number; new_teacher number;
 passed pls_integer:=0;
 procedure ok(test boolean,label varchar2) is
 begin
  if test is null or not test then raise_application_error(-20997,'FAIL: '||label); end if;
  passed:=passed+1;dbms_output.put_line('PASS '||passed||': '||label);
 end;
 procedure err(statement varchar2,wanted number,label varchar2) is actual number:=0;
 begin
  begin execute immediate statement; exception when others then actual:=sqlcode; end;
  ok(actual=wanted,label||' (expected '||wanted||', actual '||actual||')');
 end;
begin
 savepoint suite_16;
 raise_application_error(-20399,'Injected demo failure');

 if user<>'UNIVERSITY_PROJECT' then raise_application_error(-20000,'Use UNIVERSITY_PROJECT.'); end if;
 select count(*) into n from discipline_teachers;ok(n=54,'Fifty-four specialty-scoped teaching assignments');
 select count(*) into n from user_tab_columns where table_name='DISCIPLINES' and column_name='TEACHER_ID';
 ok(n=0,'Discipline no longer contains a single-teacher column');
 select count(*) into n from user_cons_columns
 where constraint_name='DISCIPLINE_TEACHERS_PK' and ((column_name='CURRICULUM_ID' and position=1) or (column_name='TEACHER_ID' and position=2));
 ok(n=2,'Composite assignment PK has ordered curriculum and teacher columns');
 select count(*) into n from (select curriculum_id from discipline_teachers group by curriculum_id having count(*)>1);
 ok(n=8,'Eight curriculum entries have multiple teachers');
 select count(*) into n from curriculum d where not exists(select 1 from discipline_teachers dt where dt.curriculum_id=d.curriculum_id);
 ok(n=0,'Every curriculum entry has at least one teacher');
 select count(*) into n from teachers t where (select count(distinct c.discipline_id) from discipline_teachers dt join curriculum c on c.curriculum_id=dt.curriculum_id where dt.teacher_id=t.teacher_id)<2;
 ok(n=0,'Every teacher leads at least two distinct disciplines');
 select min(discipline_id) into math_id from disciplines where discipline_name=unistr('\041c\0430\0442\0435\043c\0430\0442\0438\043a\0430');
 select min(discipline_id) into alg_id from disciplines where discipline_name=unistr('\0410\043b\0433\043e\0440\0438\0442\043c\0438');
 select min(discipline_id) into os_id from disciplines where discipline_name=unistr('\041e\043f\0435\0440\0430\0446\0438\043e\043d\043d\0438 \0441\0438\0441\0442\0435\043c\0438');
 select teacher_id into teacher1 from teachers where email='teacher1@university.example';
 select teacher_id into teacher2 from teachers where email='teacher2@university.example';
 select teacher_id into teacher3 from teachers where email='teacher3@university.example';
 select teacher_id into teacher6 from teachers where email='teacher6@university.example';
 select average_grade into v from v_student_averages where faculty_number='00010001';ok(v=6,'Student average remains six');
 select count(*) into n from v_academic_report where faculty_number='00010001';ok(n=4,'Academic report has one row per grade');
 select count(*) into n from v_academic_report where faculty_number='00010001' and discipline_id=math_id
 and teacher_count=2 and dbms_lob.instr(teacher_name,unistr('\041f\0435\0442\044a\0440'))>0
 and dbms_lob.instr(teacher_name,unistr('\041c\0430\0440\0438\044f'))>0;
 ok(n=1,'Academic row lists both teachers without repeating the grade');
 select count(*) into n from v_failed_exams where discipline_id=math_id;ok(n=2,'Failed students are not duplicated by teachers');
 select sum(discipline_count) into v from v_teacher_ranking;ok(v=18,'Teacher ranking counts distinct catalogue courses per teacher');
 err('begin university_api.assign_teacher('||math_id||','||teacher1||',p_specialty=>1); end;',-1,'Duplicate assignment is rejected');
 select count(*) into n from discipline_teachers;ok(n=54,'Duplicate refusal preserves all assignments');
 err('insert into discipline_teachers(curriculum_id,teacher_id) values('||math_id||','||teacher6||')',-20020,'Direct assignment INSERT guarded');
 err('update discipline_teachers set teacher_id=teacher_id where curriculum_id='||math_id,-20020,'Direct assignment UPDATE guarded');
 err('delete from discipline_teachers where curriculum_id='||math_id,-20020,'Direct assignment DELETE guarded');
 err('begin university_api.assign_teacher('||math_id||',999999,p_specialty=>1); end;',-2291,'Missing teacher rejected');
 err('begin university_api.assign_teacher(999999,'||teacher1||',p_specialty=>1); end;',-2291,'Missing discipline rejected');
 err('begin university_api.unassign_teacher(999999,'||teacher1||',p_specialty=>1); end;',-20072,'Missing assignment reported');
 university_api.unassign_teacher(math_id,teacher2,p_specialty=>1);
 select count(*) into n from discipline_teachers where curriculum_id=(select min(curriculum_id) from curriculum where discipline_id=math_id);ok(n=1,'Second teacher can be removed while minima hold');
 select count(*) into n from v_academic_report where faculty_number='00010001' and average_grade=6;ok(n=4,'Changing teacher list preserves transcript grain and average');
 err('begin university_api.unassign_teacher('||math_id||','||teacher1||',p_specialty=>1); end;',-2292,'Assignment referenced by grades cannot be removed');
 select count(*) into n from discipline_teachers where curriculum_id=(select min(curriculum_id) from curriculum where discipline_id=math_id) and teacher_id=teacher1;ok(n=1,'Last-teacher rejection restores assignment');
 err('begin university_api.unassign_teacher('||os_id||','||teacher3||',p_specialty=>1); end;',-2292,'Grading teacher assignment is protected by FK');
 err('begin university_api.replace_teacher('||os_id||','||teacher3||','||teacher1||',p_specialty=>1); end;',-2292,'Referenced replacement rolls back atomically');
 select count(*) into n from discipline_teachers where curriculum_id=(select min(curriculum_id) from curriculum where discipline_id=os_id) and teacher_id=teacher3;ok(n=1,'Rejected replacement preserves original teacher');
 discipline_teacher_ins(math_id,teacher6);
 select count(*) into n from discipline_teachers where curriculum_id=(select min(curriculum_id) from curriculum where discipline_id=math_id) and teacher_id=teacher6;ok(n=1,'Standalone assignment INSERT succeeds');
 discipline_teacher_del(math_id,teacher6);
 select count(*) into n from discipline_teachers where curriculum_id=(select min(curriculum_id) from curriculum where discipline_id=math_id) and teacher_id=teacher6;ok(n=0,'Standalone assignment DELETE succeeds');
 university_api.create_teacher_for_disciplines('MANY &',null,'Teacher',1,'+359000000077',
 'many.teacher@university.example',sys.odcinumberlist(math_id,alg_id),new_teacher,p_specialty=>1);
 select count(*) into n from discipline_teachers where teacher_id=new_teacher;ok(n=2,'New teacher can join two existing disciplines');
 select count(*) into n from disciplines;ok(n=15,'Joining existing disciplines creates no duplicate disciplines');
 select count(*) into n from v_academic_report where faculty_number='00010001' and discipline_id=math_id
 and dbms_lob.instr(teacher_name,'MANY & Teacher')>0;
 ok(n=1,'CLOB teacher aggregation preserves ampersand text');
 err('declare t number; begin university_api.create_teacher_for_disciplines(''Dup'',null,''Teacher'',1,''+3590'',''dup@university.example'',sys.odcinumberlist('||math_id||','||math_id||'),t,p_specialty=>1); end;',-1,'Repeated discipline in new teacher bundle rejected');
 select count(*) into n from teachers where email='dup@university.example';ok(n=0,'Failed bundle leaves no partial teacher');
 err('declare t number; begin university_api.create_teacher_for_disciplines(''One'',null,''Teacher'',1,''+3590'',''one@university.example'',sys.odcinumberlist('||math_id||'),t,p_specialty=>1); end;',-20030,'Existing-discipline bundle needs at least two');
 err('declare t number; ids sys.odcinumberlist; begin university_api.create_teacher_for_disciplines(''Null'',null,''Teacher'',1,''+3590'',''null@university.example'',ids,t,p_specialty=>1); end;',-20030,'NULL discipline list rejected');
 err('declare t number; begin university_api.create_teacher_for_disciplines(''Missing'',null,''Teacher'',1,''+3590'',''missing@university.example'',sys.odcinumberlist('||math_id||',999999),t,p_specialty=>1); end;',-2291,'Missing discipline rolls back teacher bundle');
 err('begin university_api.unassign_teacher('||math_id||','||new_teacher||',p_specialty=>1); end;',-20041,'New teacher minimum remains enforced');
 university_api.update_discipline(math_id,'MANY renamed mathematics');
 select count(*) into n from discipline_teachers where curriculum_id=(select min(curriculum_id) from curriculum where discipline_id=math_id);ok(n=2,'Discipline metadata update preserves all its teachers');
 -- More than 4000 characters verifies genuine CLOB aggregation rather than LISTAGG truncation.
 for i in 1..40 loop
  university_api.create_teacher_for_disciplines(rpad('Stress'||i,60,'X'),null,rpad('Teacher',60,'Y'),1,
   '+359000000088','stress'||i||'@university.example',sys.odcinumberlist(math_id,alg_id),new_teacher,p_specialty=>1);
 end loop;
 select count(*) into n from v_discipline_teachers where curriculum_id=(select min(curriculum_id) from curriculum where discipline_id=math_id) and dbms_lob.getlength(teacher_name)>4000;
 ok(n=1,'Teacher list safely exceeds VARCHAR2/LISTAGG limit');
 select count(*) into n from v_academic_report where faculty_number='00010001' and average_grade=6;
 ok(n=4,'Many teachers still leave four academic rows and average six');
 university_api.validate_rules;ok(not university_api.write_allowed,'Write guard reset after successes and failures');
 rollback to suite_16;
 select count(*) into n from discipline_teachers;ok(n=54,'Rollback restores fifty-four assignments');
 select count(*) into n from teachers;ok(n=6,'Rollback restores six teachers');
 select count(*) into n from disciplines;ok(n=15,'Rollback restores fifteen disciplines');
 select count(*) into n from grades;ok(n=64,'Rollback preserves sixty-four grades');
 select count(*) into n from students;ok(n=20,'Rollback preserves twenty students');
 select count(*) into n from user_errors;ok(n=0,'No compilation errors');
 dbms_output.put_line('MANY_TEACHERS_VALIDATION_PASSED: '||passed||' checks');
exception when others then rollback to suite_16;raise;
end;
/


declare n number;l_label study_years.year_label%type;
begin
 select count(*) into n from study_years where study_year_no=1 and year_label='TX_CHECK_13';
 if n<>1 then raise_application_error(-20398,'Demo lost earlier pending work: 16_many_teachers_validation.sql/injected_failure');end if;
 dbms_output.put_line('TX_PASS|16_many_teachers_validation.sql|injected_failure|earlier_pending_work_kept');
 rollback to transaction_case_start;
 select year_label into l_label from study_years where study_year_no=1;
 if l_label<>:tx_previous_label then raise_application_error(-20398,'Demo committed the caller transaction: 16_many_teachers_validation.sql/injected_failure');end if;
 dbms_output.put_line('TX_PASS|16_many_teachers_validation.sql|injected_failure|not_committed_and_restored');
exception when others then rollback to transaction_suite_start;raise;
end;
/


prompt TRANSACTION_CASE|17_many_teachers_demo.sql|success
savepoint transaction_case_start;
begin
 select year_label into :tx_previous_label from study_years where study_year_no=1;
 update study_years set year_label='TX_CHECK_14' where study_year_no=1;
end;
/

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


declare n number;l_label study_years.year_label%type;
begin
 select count(*) into n from study_years where study_year_no=1 and year_label='TX_CHECK_14';
 if n<>1 then raise_application_error(-20398,'Demo lost earlier pending work: 17_many_teachers_demo.sql/success');end if;
 dbms_output.put_line('TX_PASS|17_many_teachers_demo.sql|success|earlier_pending_work_kept');
 rollback to transaction_case_start;
 select year_label into l_label from study_years where study_year_no=1;
 if l_label<>:tx_previous_label then raise_application_error(-20398,'Demo committed the caller transaction: 17_many_teachers_demo.sql/success');end if;
 dbms_output.put_line('TX_PASS|17_many_teachers_demo.sql|success|not_committed_and_restored');
exception when others then rollback to transaction_suite_start;raise;
end;
/


prompt TRANSACTION_CASE|17_many_teachers_demo.sql|injected_failure
savepoint transaction_case_start;
begin
 select year_label into :tx_previous_label from study_years where study_year_no=1;
 update study_years set year_label='TX_CHECK_15' where study_year_no=1;
end;
/

-- Caller-safe demonstration: only its own savepoint is rolled back.
set define off
set serveroutput on size unlimited
whenever sqlerror continue none
declare c number;t number;
begin
 savepoint shared_teacher_demo;
 raise_application_error(-20399,'Injected demo failure');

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


declare n number;l_label study_years.year_label%type;
begin
 select count(*) into n from study_years where study_year_no=1 and year_label='TX_CHECK_15';
 if n<>1 then raise_application_error(-20398,'Demo lost earlier pending work: 17_many_teachers_demo.sql/injected_failure');end if;
 dbms_output.put_line('TX_PASS|17_many_teachers_demo.sql|injected_failure|earlier_pending_work_kept');
 rollback to transaction_case_start;
 select year_label into l_label from study_years where study_year_no=1;
 if l_label<>:tx_previous_label then raise_application_error(-20398,'Demo committed the caller transaction: 17_many_teachers_demo.sql/injected_failure');end if;
 dbms_output.put_line('TX_PASS|17_many_teachers_demo.sql|injected_failure|not_committed_and_restored');
exception when others then rollback to transaction_suite_start;raise;
end;
/


prompt TRANSACTION_CASE|18_crud_all_tables.sql|success
savepoint transaction_case_start;
begin
 select year_label into :tx_previous_label from study_years where study_year_no=1;
 update study_years set year_label='TX_CHECK_16' where study_year_no=1;
end;
/

-- C=INSERT, R=SELECT, U=UPDATE, D=DELETE: one actual operation of each kind
-- for all eleven tables. Protected tables are changed through UNIVERSITY_API.
-- Run with F5 in SQL Developer after installing the current 02_programs.sql.
-- No COMMIT or DDL. Own changes are rolled back; caller's earlier work is kept.
-- Sequences advance normally even when table changes are rolled back.
set define off
set serveroutput on size unlimited
whenever sqlerror continue none

declare
    l_checks pls_integer:=0;
    l_id number; l_year number; l_sem number; l_title number; l_specialty number;
    l_teacher number; l_other number; l_fixture_teacher number; l_discipline number; l_curriculum number; l_temp_specialty number;
    l_courses sys.odcinumberlist;
    l_grades university_api.t_grade_list;
    l_student varchar2(20):='CRUD_'||substr(rawtohex(sys_guid()),1,15);
    l_name varchar2(254); l_n number; l_term number;
    type t_names is table of varchar2(40) index by pls_integer;
    type t_snapshots is table of clob index by pls_integer;
    l_tables t_names; l_order t_names; l_before t_snapshots; l_after clob;
    procedure ok(p_test boolean,p_message varchar2) is
    begin
        if p_test is null or not p_test then raise_application_error(-20801,p_message); end if;
        l_checks:=l_checks+1;
        dbms_output.put_line('PASS: '||p_message);
    end;
    procedure snapshot_before is
    begin
        l_tables(1):='SPECIALTIES'; l_order(1):='specialty_id';
        l_tables(2):='ACADEMIC_TITLES'; l_order(2):='title_id';
        l_tables(3):='STUDY_YEARS'; l_order(3):='study_year_no';
        l_tables(4):='SEMESTERS'; l_order(4):='semester_no';
        l_tables(5):='GRADE_SCALE'; l_order(5):='grade_value';
        l_tables(6):='STUDENTS'; l_order(6):='faculty_number';
        l_tables(7):='TEACHERS'; l_order(7):='teacher_id';
        l_tables(8):='DISCIPLINES'; l_order(8):='discipline_id';
        l_tables(9):='DISCIPLINE_TEACHERS'; l_order(9):='curriculum_id,teacher_id,academic_year';
        l_tables(10):='GRADES'; l_order(10):='faculty_number,curriculum_id';
        l_tables(11):='CURRICULUM'; l_order(11):='curriculum_id';
        for i in 1..11 loop
            l_before(i):=dbms_xmlgen.getxml('select * from '||l_tables(i)||' order by '||l_order(i));
        end loop;
    end;
begin
    if user<>'UNIVERSITY_PROJECT' then raise_application_error(-20000,'Use UNIVERSITY_PROJECT.'); end if;
    savepoint crud_demo_start;
    lock table students,teachers,disciplines,discipline_teachers,grades,
        specialties,academic_titles,study_years,semesters,grade_scale,curriculum in exclusive mode nowait;
    snapshot_before;
    select min(specialty_id) into l_specialty from specialties;
    select min(title_id) into l_title from academic_titles;
    select min(study_year_no) into l_year from study_years;
    select min(semester_no) into l_sem from semesters;
    select min(teacher_id) into l_teacher from teachers;
    select discipline_id bulk collect into l_courses from
        (select discipline_id from disciplines order by discipline_id) where rownum<=3;
    if l_courses.count<3 or l_teacher is null then
        raise_application_error(-20802,'Load the supplied sample data first.');
    end if;

    -- SPECIALTIES: INSERT / SELECT / UPDATE / DELETE.
    insert into specialties(specialty_name) values('CRUD specialty') returning specialty_id into l_id;
    ok(sql%rowcount=1,'SPECIALTIES C');
    select specialty_name into l_name from specialties where specialty_id=l_id;
    ok(l_name='CRUD specialty','SPECIALTIES R');
    update specialties set specialty_name='CRUD specialty updated' where specialty_id=l_id;
    select specialty_name into l_name from specialties where specialty_id=l_id;
    ok(l_name='CRUD specialty updated','SPECIALTIES U');
    delete from specialties where specialty_id=l_id;
    ok(sql%rowcount=1,'SPECIALTIES D');

    -- ACADEMIC_TITLES.
    insert into academic_titles(title_name) values('CRUD title') returning title_id into l_id;
    ok(sql%rowcount=1,'ACADEMIC_TITLES C');
    select title_name into l_name from academic_titles where title_id=l_id;
    ok(l_name='CRUD title','ACADEMIC_TITLES R');
    update academic_titles set title_name='CRUD title updated' where title_id=l_id;
    select title_name into l_name from academic_titles where title_id=l_id;
    ok(l_name='CRUD title updated','ACADEMIC_TITLES U');
    delete from academic_titles where title_id=l_id;
    ok(sql%rowcount=1,'ACADEMIC_TITLES D');

    -- STUDY_YEARS: use a free positive natural key.
    select max(study_year_no)+1 into l_id from study_years;
    insert into study_years values(l_id,'CRUD year');
    ok(sql%rowcount=1,'STUDY_YEARS C');
    select year_label into l_name from study_years where study_year_no=l_id;
    ok(l_name='CRUD year','STUDY_YEARS R');
    update study_years set year_label='CRUD year updated' where study_year_no=l_id;
    select year_label into l_name from study_years where study_year_no=l_id;
    ok(l_name='CRUD year updated','STUDY_YEARS U');
    delete from study_years where study_year_no=l_id;
    ok(sql%rowcount=1,'STUDY_YEARS D');

    -- SEMESTERS: an unused fixture year keeps the year/term formula valid.
    insert into study_years values(l_id,'CRUD semester fixture');
    l_n:=2*(l_id-1)+1;
    insert into semesters values(l_n,l_id,1);
    ok(sql%rowcount=1,'SEMESTERS C');
    select term_no into l_term from semesters where semester_no=l_n;
    ok(l_term=1,'SEMESTERS R');
    update semesters set semester_no=l_n+1,term_no=2 where semester_no=l_n;
    select term_no into l_term from semesters where semester_no=l_n+1;
    ok(l_term=2,'SEMESTERS U');
    delete from semesters where semester_no=l_n+1;
    ok(sql%rowcount=1,'SEMESTERS D');
    delete from study_years where study_year_no=l_id;

    -- GRADE_SCALE already contains all five legal values (2..6).
    -- In a savepoint, move references 6 -> 5, free 6, and demonstrate CRUD.
    -- Restore BOTH the original scale row and grades immediately afterwards.
    savepoint crud_scale_fixture;
    for g in (select g.faculty_number,c.discipline_id,g.grade_date from grades g join curriculum c on c.curriculum_id=g.curriculum_id where g.grade_value=6) loop
        university_api.set_grade(g.faculty_number,g.discipline_id,5,g.grade_date);
    end loop;
    delete from grade_scale where grade_value=6;
    insert into grade_scale values(6,'CRUD excellent',1);
    ok(sql%rowcount=1,'GRADE_SCALE C');
    select grade_label into l_name from grade_scale where grade_value=6;
    ok(l_name='CRUD excellent','GRADE_SCALE R');
    update grade_scale set grade_label='CRUD excellent updated' where grade_value=6;
    select grade_label into l_name from grade_scale where grade_value=6;
    ok(l_name='CRUD excellent updated','GRADE_SCALE U');
    delete from grade_scale where grade_value=6;
    ok(sql%rowcount=1,'GRADE_SCALE D');
    rollback to crud_scale_fixture;

    -- TEACHERS: create a teacher with two existing courses, then remove him.
    university_api.create_teacher_for_disciplines('CRUD',null,'Teacher',l_title,
        '+359000009999','crud.teacher@university.example',
        sys.odcinumberlist(l_courses(1),l_courses(2)),l_id,p_specialty=>1);
    select count(*) into l_n from teachers where teacher_id=l_id;
    ok(l_n=1,'TEACHERS C');
    select first_name into l_name from teachers where teacher_id=l_id;
    ok(l_name='CRUD','TEACHERS R');
    university_api.update_teacher(l_id,'CRUD updated',null,'Teacher',l_title,
        '+359000009998','crud.teacher.updated@university.example');
    select first_name into l_name from teachers where teacher_id=l_id;
    ok(l_name='CRUD updated','TEACHERS U');
    university_api.delete_teacher(l_id);
    select count(*) into l_n from teachers where teacher_id=l_id;
    ok(l_n=0,'TEACHERS D');

    -- DISCIPLINES: no enrolled students; teacher keeps his original courses.
    university_api.add_discipline('CRUD discipline',l_sem,l_teacher,l_discipline,p_specialty=>1);
    select count(*) into l_n from disciplines where discipline_id=l_discipline;
    ok(l_n=1,'DISCIPLINES C');
    select discipline_name into l_name from disciplines where discipline_id=l_discipline;
    ok(l_name='CRUD discipline','DISCIPLINES R');
    university_api.update_discipline(l_discipline,'CRUD discipline updated');
    select discipline_name into l_name from disciplines where discipline_id=l_discipline;
    ok(l_name='CRUD discipline updated','DISCIPLINES U');
    university_api.delete_discipline(l_discipline);
    select count(*) into l_n from disciplines where discipline_id=l_discipline;
    ok(l_n=0,'DISCIPLINES D');

    -- STUDENTS: create together with two mandatory grades.
    l_grades(1).teacher_id:=1;l_grades(2).teacher_id:=1;
    l_grades(1).discipline_id:=l_courses(1); l_grades(1).grade_value:=5;
    l_grades(1).grade_date:=date '2026-10-13';
    l_grades(2).discipline_id:=l_courses(2); l_grades(2).grade_value:=6;
    l_grades(2).grade_date:=date '2026-10-13';
    university_api.create_student(l_student,'CRUD',null,'Student',l_specialty,l_year,
        'crud.student@university.example',l_grades);
    select count(*) into l_n from students where faculty_number=l_student;
    ok(l_n=1,'STUDENTS C');
    select first_name into l_name from students where faculty_number=l_student;
    ok(l_name='CRUD','STUDENTS R');
    university_api.update_student(l_student,'CRUD updated',null,'Student',l_specialty,l_year,
        'crud.student.updated@university.example');
    select first_name into l_name from students where faculty_number=l_student;
    ok(l_name='CRUD updated','STUDENTS U');

    -- GRADES: third grade can be deleted while the student retains two.
    grade_ins(l_student,l_courses(3),4,date '2026-10-13');
    select count(*) into l_n from grades where faculty_number=l_student and curriculum_id=university_api.curriculum_for(l_student,l_courses(3));
    ok(l_n=1,'GRADES C');
    select grade_value into l_n from grades where faculty_number=l_student and curriculum_id=university_api.curriculum_for(l_student,l_courses(3));
    ok(l_n=4,'GRADES R');
    grade_upd(l_student,l_courses(3),5,date '2026-10-14');
    select grade_value into l_n from grades where faculty_number=l_student and curriculum_id=university_api.curriculum_for(l_student,l_courses(3));
    ok(l_n=5,'GRADES U');
    university_api.delete_grade(l_student,l_courses(3));
    select count(*) into l_n from grades where faculty_number=l_student and curriculum_id=university_api.curriculum_for(l_student,l_courses(3));
    ok(l_n=0,'GRADES D');
    university_api.delete_student(l_student);
    select count(*) into l_n from students where faculty_number=l_student;
    ok(l_n=0,'STUDENTS D');

    -- DISCIPLINE_TEACHERS: create an extra assignment, update its teacher,
    -- then delete it. Every course always keeps its original teacher(s).
    university_api.create_teacher_for_disciplines('CRUD',null,'Assignment fixture',l_title,
        '+359000009997','crud.assignment@university.example',
        sys.odcinumberlist(l_courses(1),l_courses(2)),l_fixture_teacher,p_specialty=>1);
    select min(teacher_id) into l_other from teachers t
    where t.teacher_id<>l_fixture_teacher and not exists
        (select 1 from discipline_teachers dt where dt.teacher_id=t.teacher_id and dt.curriculum_id=(select curriculum_id from curriculum where specialty_id=l_specialty and discipline_id=l_courses(3)));
    if l_other is null then raise_application_error(-20802,'No free co-teacher for this demonstration.'); end if;
    university_api.assign_teacher(l_courses(3),l_fixture_teacher,p_specialty=>1);
    select count(*) into l_n from discipline_teachers where curriculum_id=(select curriculum_id from curriculum where specialty_id=l_specialty and discipline_id=l_courses(3)) and teacher_id=l_fixture_teacher;
    ok(l_n=1,'DISCIPLINE_TEACHERS C');
    select teacher_id into l_n from discipline_teachers where curriculum_id=(select curriculum_id from curriculum where specialty_id=l_specialty and discipline_id=l_courses(3)) and teacher_id=l_fixture_teacher;
    ok(l_n=l_fixture_teacher,'DISCIPLINE_TEACHERS R');
    university_api.replace_teacher(l_courses(3),l_fixture_teacher,l_other,p_specialty=>1);
    select count(*) into l_n from discipline_teachers where curriculum_id=(select curriculum_id from curriculum where specialty_id=l_specialty and discipline_id=l_courses(3)) and teacher_id=l_other;
    ok(l_n=1,'DISCIPLINE_TEACHERS U');
    university_api.unassign_teacher(l_courses(3),l_other,p_specialty=>1);
    select count(*) into l_n from discipline_teachers where curriculum_id=(select curriculum_id from curriculum where specialty_id=l_specialty and discipline_id=l_courses(3)) and teacher_id=l_other;
    ok(l_n=0,'DISCIPLINE_TEACHERS D');
    university_api.delete_teacher(l_fixture_teacher);


    -- CURRICULUM: a course may have different semesters in different specialties.
    insert into specialties(specialty_name) values('CRUD curriculum fixture') returning specialty_id into l_temp_specialty;
    university_api.add_curriculum(l_temp_specialty,l_courses(1),1,l_teacher,l_curriculum);
    select count(*) into l_n from curriculum where curriculum_id=l_curriculum;
    ok(l_n=1,'CURRICULUM C');
    select semester_no into l_n from curriculum where curriculum_id=l_curriculum;
    ok(l_n=1,'CURRICULUM R');
    university_api.update_curriculum(l_curriculum,2);
    select semester_no into l_n from curriculum where curriculum_id=l_curriculum;
    ok(l_n=2,'CURRICULUM U');
    university_api.delete_curriculum(l_curriculum);
    select count(*) into l_n from curriculum where curriculum_id=l_curriculum;
    ok(l_n=0,'CURRICULUM D');
    delete from specialties where specialty_id=l_temp_specialty;

    university_api.validate_rules;
    ok(l_checks=44,'44 CRUD operations actually succeeded');
    rollback to crud_demo_start;
    for i in 1..11 loop
        l_after:=dbms_xmlgen.getxml('select * from '||l_tables(i)||' order by '||l_order(i));
        ok(dbms_lob.compare(l_before(i),l_after)=0,l_tables(i)||' all rows and fields restored');
        dbms_lob.freetemporary(l_before(i)); dbms_lob.freetemporary(l_after);
    end loop;
    dbms_output.put_line('CRUD_ALL_TABLES_PASSED: 44 operations; 11 tables; 56 checks; own changes rolled back');
exception when others then
    rollback to crud_demo_start;
    raise;
end;
/


declare n number;l_label study_years.year_label%type;
begin
 select count(*) into n from study_years where study_year_no=1 and year_label='TX_CHECK_16';
 if n<>1 then raise_application_error(-20398,'Demo lost earlier pending work: 18_crud_all_tables.sql/success');end if;
 dbms_output.put_line('TX_PASS|18_crud_all_tables.sql|success|earlier_pending_work_kept');
 rollback to transaction_case_start;
 select year_label into l_label from study_years where study_year_no=1;
 if l_label<>:tx_previous_label then raise_application_error(-20398,'Demo committed the caller transaction: 18_crud_all_tables.sql/success');end if;
 dbms_output.put_line('TX_PASS|18_crud_all_tables.sql|success|not_committed_and_restored');
exception when others then rollback to transaction_suite_start;raise;
end;
/


prompt TRANSACTION_CASE|18_crud_all_tables.sql|injected_failure
savepoint transaction_case_start;
begin
 select year_label into :tx_previous_label from study_years where study_year_no=1;
 update study_years set year_label='TX_CHECK_17' where study_year_no=1;
end;
/

-- C=INSERT, R=SELECT, U=UPDATE, D=DELETE: one actual operation of each kind
-- for all eleven tables. Protected tables are changed through UNIVERSITY_API.
-- Run with F5 in SQL Developer after installing the current 02_programs.sql.
-- No COMMIT or DDL. Own changes are rolled back; caller's earlier work is kept.
-- Sequences advance normally even when table changes are rolled back.
set define off
set serveroutput on size unlimited
whenever sqlerror continue none

declare
    l_checks pls_integer:=0;
    l_id number; l_year number; l_sem number; l_title number; l_specialty number;
    l_teacher number; l_other number; l_fixture_teacher number; l_discipline number; l_curriculum number; l_temp_specialty number;
    l_courses sys.odcinumberlist;
    l_grades university_api.t_grade_list;
    l_student varchar2(20):='CRUD_'||substr(rawtohex(sys_guid()),1,15);
    l_name varchar2(254); l_n number; l_term number;
    type t_names is table of varchar2(40) index by pls_integer;
    type t_snapshots is table of clob index by pls_integer;
    l_tables t_names; l_order t_names; l_before t_snapshots; l_after clob;
    procedure ok(p_test boolean,p_message varchar2) is
    begin
        if p_test is null or not p_test then raise_application_error(-20801,p_message); end if;
        l_checks:=l_checks+1;
        dbms_output.put_line('PASS: '||p_message);
    end;
    procedure snapshot_before is
    begin
        l_tables(1):='SPECIALTIES'; l_order(1):='specialty_id';
        l_tables(2):='ACADEMIC_TITLES'; l_order(2):='title_id';
        l_tables(3):='STUDY_YEARS'; l_order(3):='study_year_no';
        l_tables(4):='SEMESTERS'; l_order(4):='semester_no';
        l_tables(5):='GRADE_SCALE'; l_order(5):='grade_value';
        l_tables(6):='STUDENTS'; l_order(6):='faculty_number';
        l_tables(7):='TEACHERS'; l_order(7):='teacher_id';
        l_tables(8):='DISCIPLINES'; l_order(8):='discipline_id';
        l_tables(9):='DISCIPLINE_TEACHERS'; l_order(9):='curriculum_id,teacher_id,academic_year';
        l_tables(10):='GRADES'; l_order(10):='faculty_number,curriculum_id';
        l_tables(11):='CURRICULUM'; l_order(11):='curriculum_id';
        for i in 1..11 loop
            l_before(i):=dbms_xmlgen.getxml('select * from '||l_tables(i)||' order by '||l_order(i));
        end loop;
    end;
begin
    if user<>'UNIVERSITY_PROJECT' then raise_application_error(-20000,'Use UNIVERSITY_PROJECT.'); end if;
    savepoint crud_demo_start;
 raise_application_error(-20399,'Injected demo failure');

    lock table students,teachers,disciplines,discipline_teachers,grades,
        specialties,academic_titles,study_years,semesters,grade_scale,curriculum in exclusive mode nowait;
    snapshot_before;
    select min(specialty_id) into l_specialty from specialties;
    select min(title_id) into l_title from academic_titles;
    select min(study_year_no) into l_year from study_years;
    select min(semester_no) into l_sem from semesters;
    select min(teacher_id) into l_teacher from teachers;
    select discipline_id bulk collect into l_courses from
        (select discipline_id from disciplines order by discipline_id) where rownum<=3;
    if l_courses.count<3 or l_teacher is null then
        raise_application_error(-20802,'Load the supplied sample data first.');
    end if;

    -- SPECIALTIES: INSERT / SELECT / UPDATE / DELETE.
    insert into specialties(specialty_name) values('CRUD specialty') returning specialty_id into l_id;
    ok(sql%rowcount=1,'SPECIALTIES C');
    select specialty_name into l_name from specialties where specialty_id=l_id;
    ok(l_name='CRUD specialty','SPECIALTIES R');
    update specialties set specialty_name='CRUD specialty updated' where specialty_id=l_id;
    select specialty_name into l_name from specialties where specialty_id=l_id;
    ok(l_name='CRUD specialty updated','SPECIALTIES U');
    delete from specialties where specialty_id=l_id;
    ok(sql%rowcount=1,'SPECIALTIES D');

    -- ACADEMIC_TITLES.
    insert into academic_titles(title_name) values('CRUD title') returning title_id into l_id;
    ok(sql%rowcount=1,'ACADEMIC_TITLES C');
    select title_name into l_name from academic_titles where title_id=l_id;
    ok(l_name='CRUD title','ACADEMIC_TITLES R');
    update academic_titles set title_name='CRUD title updated' where title_id=l_id;
    select title_name into l_name from academic_titles where title_id=l_id;
    ok(l_name='CRUD title updated','ACADEMIC_TITLES U');
    delete from academic_titles where title_id=l_id;
    ok(sql%rowcount=1,'ACADEMIC_TITLES D');

    -- STUDY_YEARS: use a free positive natural key.
    select max(study_year_no)+1 into l_id from study_years;
    insert into study_years values(l_id,'CRUD year');
    ok(sql%rowcount=1,'STUDY_YEARS C');
    select year_label into l_name from study_years where study_year_no=l_id;
    ok(l_name='CRUD year','STUDY_YEARS R');
    update study_years set year_label='CRUD year updated' where study_year_no=l_id;
    select year_label into l_name from study_years where study_year_no=l_id;
    ok(l_name='CRUD year updated','STUDY_YEARS U');
    delete from study_years where study_year_no=l_id;
    ok(sql%rowcount=1,'STUDY_YEARS D');

    -- SEMESTERS: an unused fixture year keeps the year/term formula valid.
    insert into study_years values(l_id,'CRUD semester fixture');
    l_n:=2*(l_id-1)+1;
    insert into semesters values(l_n,l_id,1);
    ok(sql%rowcount=1,'SEMESTERS C');
    select term_no into l_term from semesters where semester_no=l_n;
    ok(l_term=1,'SEMESTERS R');
    update semesters set semester_no=l_n+1,term_no=2 where semester_no=l_n;
    select term_no into l_term from semesters where semester_no=l_n+1;
    ok(l_term=2,'SEMESTERS U');
    delete from semesters where semester_no=l_n+1;
    ok(sql%rowcount=1,'SEMESTERS D');
    delete from study_years where study_year_no=l_id;

    -- GRADE_SCALE already contains all five legal values (2..6).
    -- In a savepoint, move references 6 -> 5, free 6, and demonstrate CRUD.
    -- Restore BOTH the original scale row and grades immediately afterwards.
    savepoint crud_scale_fixture;
    for g in (select g.faculty_number,c.discipline_id,g.grade_date from grades g join curriculum c on c.curriculum_id=g.curriculum_id where g.grade_value=6) loop
        university_api.set_grade(g.faculty_number,g.discipline_id,5,g.grade_date);
    end loop;
    delete from grade_scale where grade_value=6;
    insert into grade_scale values(6,'CRUD excellent',1);
    ok(sql%rowcount=1,'GRADE_SCALE C');
    select grade_label into l_name from grade_scale where grade_value=6;
    ok(l_name='CRUD excellent','GRADE_SCALE R');
    update grade_scale set grade_label='CRUD excellent updated' where grade_value=6;
    select grade_label into l_name from grade_scale where grade_value=6;
    ok(l_name='CRUD excellent updated','GRADE_SCALE U');
    delete from grade_scale where grade_value=6;
    ok(sql%rowcount=1,'GRADE_SCALE D');
    rollback to crud_scale_fixture;

    -- TEACHERS: create a teacher with two existing courses, then remove him.
    university_api.create_teacher_for_disciplines('CRUD',null,'Teacher',l_title,
        '+359000009999','crud.teacher@university.example',
        sys.odcinumberlist(l_courses(1),l_courses(2)),l_id,p_specialty=>1);
    select count(*) into l_n from teachers where teacher_id=l_id;
    ok(l_n=1,'TEACHERS C');
    select first_name into l_name from teachers where teacher_id=l_id;
    ok(l_name='CRUD','TEACHERS R');
    university_api.update_teacher(l_id,'CRUD updated',null,'Teacher',l_title,
        '+359000009998','crud.teacher.updated@university.example');
    select first_name into l_name from teachers where teacher_id=l_id;
    ok(l_name='CRUD updated','TEACHERS U');
    university_api.delete_teacher(l_id);
    select count(*) into l_n from teachers where teacher_id=l_id;
    ok(l_n=0,'TEACHERS D');

    -- DISCIPLINES: no enrolled students; teacher keeps his original courses.
    university_api.add_discipline('CRUD discipline',l_sem,l_teacher,l_discipline,p_specialty=>1);
    select count(*) into l_n from disciplines where discipline_id=l_discipline;
    ok(l_n=1,'DISCIPLINES C');
    select discipline_name into l_name from disciplines where discipline_id=l_discipline;
    ok(l_name='CRUD discipline','DISCIPLINES R');
    university_api.update_discipline(l_discipline,'CRUD discipline updated');
    select discipline_name into l_name from disciplines where discipline_id=l_discipline;
    ok(l_name='CRUD discipline updated','DISCIPLINES U');
    university_api.delete_discipline(l_discipline);
    select count(*) into l_n from disciplines where discipline_id=l_discipline;
    ok(l_n=0,'DISCIPLINES D');

    -- STUDENTS: create together with two mandatory grades.
    l_grades(1).teacher_id:=1;l_grades(2).teacher_id:=1;
    l_grades(1).discipline_id:=l_courses(1); l_grades(1).grade_value:=5;
    l_grades(1).grade_date:=date '2026-10-13';
    l_grades(2).discipline_id:=l_courses(2); l_grades(2).grade_value:=6;
    l_grades(2).grade_date:=date '2026-10-13';
    university_api.create_student(l_student,'CRUD',null,'Student',l_specialty,l_year,
        'crud.student@university.example',l_grades);
    select count(*) into l_n from students where faculty_number=l_student;
    ok(l_n=1,'STUDENTS C');
    select first_name into l_name from students where faculty_number=l_student;
    ok(l_name='CRUD','STUDENTS R');
    university_api.update_student(l_student,'CRUD updated',null,'Student',l_specialty,l_year,
        'crud.student.updated@university.example');
    select first_name into l_name from students where faculty_number=l_student;
    ok(l_name='CRUD updated','STUDENTS U');

    -- GRADES: third grade can be deleted while the student retains two.
    grade_ins(l_student,l_courses(3),4,date '2026-10-13');
    select count(*) into l_n from grades where faculty_number=l_student and curriculum_id=university_api.curriculum_for(l_student,l_courses(3));
    ok(l_n=1,'GRADES C');
    select grade_value into l_n from grades where faculty_number=l_student and curriculum_id=university_api.curriculum_for(l_student,l_courses(3));
    ok(l_n=4,'GRADES R');
    grade_upd(l_student,l_courses(3),5,date '2026-10-14');
    select grade_value into l_n from grades where faculty_number=l_student and curriculum_id=university_api.curriculum_for(l_student,l_courses(3));
    ok(l_n=5,'GRADES U');
    university_api.delete_grade(l_student,l_courses(3));
    select count(*) into l_n from grades where faculty_number=l_student and curriculum_id=university_api.curriculum_for(l_student,l_courses(3));
    ok(l_n=0,'GRADES D');
    university_api.delete_student(l_student);
    select count(*) into l_n from students where faculty_number=l_student;
    ok(l_n=0,'STUDENTS D');

    -- DISCIPLINE_TEACHERS: create an extra assignment, update its teacher,
    -- then delete it. Every course always keeps its original teacher(s).
    university_api.create_teacher_for_disciplines('CRUD',null,'Assignment fixture',l_title,
        '+359000009997','crud.assignment@university.example',
        sys.odcinumberlist(l_courses(1),l_courses(2)),l_fixture_teacher,p_specialty=>1);
    select min(teacher_id) into l_other from teachers t
    where t.teacher_id<>l_fixture_teacher and not exists
        (select 1 from discipline_teachers dt where dt.teacher_id=t.teacher_id and dt.curriculum_id=(select curriculum_id from curriculum where specialty_id=l_specialty and discipline_id=l_courses(3)));
    if l_other is null then raise_application_error(-20802,'No free co-teacher for this demonstration.'); end if;
    university_api.assign_teacher(l_courses(3),l_fixture_teacher,p_specialty=>1);
    select count(*) into l_n from discipline_teachers where curriculum_id=(select curriculum_id from curriculum where specialty_id=l_specialty and discipline_id=l_courses(3)) and teacher_id=l_fixture_teacher;
    ok(l_n=1,'DISCIPLINE_TEACHERS C');
    select teacher_id into l_n from discipline_teachers where curriculum_id=(select curriculum_id from curriculum where specialty_id=l_specialty and discipline_id=l_courses(3)) and teacher_id=l_fixture_teacher;
    ok(l_n=l_fixture_teacher,'DISCIPLINE_TEACHERS R');
    university_api.replace_teacher(l_courses(3),l_fixture_teacher,l_other,p_specialty=>1);
    select count(*) into l_n from discipline_teachers where curriculum_id=(select curriculum_id from curriculum where specialty_id=l_specialty and discipline_id=l_courses(3)) and teacher_id=l_other;
    ok(l_n=1,'DISCIPLINE_TEACHERS U');
    university_api.unassign_teacher(l_courses(3),l_other,p_specialty=>1);
    select count(*) into l_n from discipline_teachers where curriculum_id=(select curriculum_id from curriculum where specialty_id=l_specialty and discipline_id=l_courses(3)) and teacher_id=l_other;
    ok(l_n=0,'DISCIPLINE_TEACHERS D');
    university_api.delete_teacher(l_fixture_teacher);


    -- CURRICULUM: a course may have different semesters in different specialties.
    insert into specialties(specialty_name) values('CRUD curriculum fixture') returning specialty_id into l_temp_specialty;
    university_api.add_curriculum(l_temp_specialty,l_courses(1),1,l_teacher,l_curriculum);
    select count(*) into l_n from curriculum where curriculum_id=l_curriculum;
    ok(l_n=1,'CURRICULUM C');
    select semester_no into l_n from curriculum where curriculum_id=l_curriculum;
    ok(l_n=1,'CURRICULUM R');
    university_api.update_curriculum(l_curriculum,2);
    select semester_no into l_n from curriculum where curriculum_id=l_curriculum;
    ok(l_n=2,'CURRICULUM U');
    university_api.delete_curriculum(l_curriculum);
    select count(*) into l_n from curriculum where curriculum_id=l_curriculum;
    ok(l_n=0,'CURRICULUM D');
    delete from specialties where specialty_id=l_temp_specialty;

    university_api.validate_rules;
    ok(l_checks=44,'44 CRUD operations actually succeeded');
    rollback to crud_demo_start;
    for i in 1..11 loop
        l_after:=dbms_xmlgen.getxml('select * from '||l_tables(i)||' order by '||l_order(i));
        ok(dbms_lob.compare(l_before(i),l_after)=0,l_tables(i)||' all rows and fields restored');
        dbms_lob.freetemporary(l_before(i)); dbms_lob.freetemporary(l_after);
    end loop;
    dbms_output.put_line('CRUD_ALL_TABLES_PASSED: 44 operations; 11 tables; 56 checks; own changes rolled back');
exception when others then
    rollback to crud_demo_start;
    raise;
end;
/


declare n number;l_label study_years.year_label%type;
begin
 select count(*) into n from study_years where study_year_no=1 and year_label='TX_CHECK_17';
 if n<>1 then raise_application_error(-20398,'Demo lost earlier pending work: 18_crud_all_tables.sql/injected_failure');end if;
 dbms_output.put_line('TX_PASS|18_crud_all_tables.sql|injected_failure|earlier_pending_work_kept');
 rollback to transaction_case_start;
 select year_label into l_label from study_years where study_year_no=1;
 if l_label<>:tx_previous_label then raise_application_error(-20398,'Demo committed the caller transaction: 18_crud_all_tables.sql/injected_failure');end if;
 dbms_output.put_line('TX_PASS|18_crud_all_tables.sql|injected_failure|not_committed_and_restored');
exception when others then rollback to transaction_suite_start;raise;
end;
/


prompt TRANSACTION_CASE|19_crud_validation.sql|success
savepoint transaction_case_start;
begin
 select year_label into :tx_previous_label from study_years where study_year_no=1;
 update study_years set year_label='TX_CHECK_18' where study_year_no=1;
end;
/

-- Negative/atomicity checks for the four new DELETE operations.
-- Own fixtures only; no COMMIT; all test changes are rolled back.
set define off
set serveroutput on size unlimited
whenever sqlerror continue none
declare
    l_checks pls_integer:=0;
    l_student varchar2(20):='CRUD_FAIL_'||substr(rawtohex(sys_guid()),1,10);
    l_inputs university_api.t_discipline_list;
    l_grades university_api.t_grade_list;
    l_ids sys.odcinumberlist;
    l_teacher number; l_original_teacher number;
    l_title number; l_specialty number; l_year number; l_sem number;
    l_n number; l_name varchar2(60); l_base varchar2(200);
    procedure ok(p_test boolean,p_message varchar2) is
    begin
        if p_test is null or not p_test then raise_application_error(-20811,p_message); end if;
        l_checks:=l_checks+1; dbms_output.put_line('PASS: '||p_message);
    end;
    procedure rejects(p_sql varchar2,p_code number,p_message varchar2) is
        l_actual number:=0;
    begin
        begin execute immediate p_sql; exception when others then l_actual:=sqlcode; end;
        ok(l_actual=p_code,p_message||' (SQLCODE '||l_actual||')');
    end;
    function core_counts return varchar2 is r varchar2(200);
    begin
        select (select count(*) from students)||'/'||(select count(*) from teachers)||'/'||
            (select count(*) from disciplines)||'/'||(select count(*) from grades)||'/'||
            (select count(*) from discipline_teachers)||'/'||(select count(*) from curriculum) into r from dual;
        return r;
    end;
begin
    if user<>'UNIVERSITY_PROJECT' then raise_application_error(-20000,'Use UNIVERSITY_PROJECT.'); end if;
    savepoint crud_validation_start;
    lock table students,teachers,disciplines,curriculum,discipline_teachers,grades in exclusive mode nowait;
    l_base:=core_counts;
    rejects('begin university_api.delete_student('''||l_student||'''); end;',-20043,'Missing student rejected');
    rejects('begin university_api.delete_teacher(-1); end;',-20045,'Missing teacher rejected');
    rejects('begin university_api.delete_discipline(-1); end;',-20046,'Missing discipline rejected');
    rejects('begin university_api.delete_grade('''||l_student||''',-1); end;',-20141,'Missing student curriculum rejected');
    rejects('delete from grades where faculty_number='''||l_student||'''',-20020,'Direct DELETE guard stays active');
    select min(title_id) into l_title from academic_titles;
    select min(specialty_id) into l_specialty from specialties;
    select min(study_year_no) into l_year from study_years;
    select min(semester_no) into l_sem from semesters;
    select min(teacher_id) into l_original_teacher from teachers;
    for i in 1..3 loop
        l_inputs(i).discipline_name:='CRUD delete fixture '||i;
        l_inputs(i).semester_no:=l_sem;l_inputs(i).specialty_id:=l_specialty;
    end loop;
    university_api.create_teacher('CRUD',null,'Delete fixture',l_title,'+359000009990',
        'crud.delete@university.example',l_inputs,l_teacher,l_ids);
    for i in 1..2 loop
        l_grades(i).discipline_id:=l_ids(i); l_grades(i).grade_value:=5;
        l_grades(i).grade_date:=date '2026-10-13';
    end loop;
    university_api.create_student(l_student,'CRUD',null,'Delete fixture',l_specialty,l_year,
        'crud.delete.student@university.example',l_grades);
    university_api.update_student(l_student,'Prior change',null,'Delete fixture',l_specialty,l_year,
        'crud.delete.student@university.example');
    rejects('begin university_api.delete_grade('''||l_student||''','||l_ids(1)||'); end;',
        -20042,'Student cannot lose his second grade');
    select count(*) into l_n from grades where faculty_number=l_student;
    ok(l_n=2,'Failed grade DELETE preserves both grades');
    select first_name into l_name from students where faculty_number=l_student;
    ok(l_name='Prior change','Failed operation keeps caller prior changes');
    rejects('begin university_api.delete_discipline('||l_ids(1)||'); end;',
        -20042,'Discipline DELETE checks affected students');
    select count(*) into l_n from disciplines d join curriculum c on c.discipline_id=d.discipline_id join discipline_teachers dt on dt.curriculum_id=c.curriculum_id
        join grades g on g.curriculum_id=c.curriculum_id
        where d.discipline_id=l_ids(1) and dt.teacher_id=l_teacher and g.faculty_number=l_student;
    ok(l_n=1,'Failed discipline DELETE restores course, assignment and grade');
    rejects('begin university_api.delete_teacher('||l_teacher||'); end;',
        -2292,'Teacher referenced by grades cannot be deleted');
    select count(*) into l_n from discipline_teachers where teacher_id=l_teacher;
    ok(l_n=3,'Failed teacher DELETE restores all assignments');
    university_api.set_grade(l_student,l_ids(3),6,date '2026-10-13');
    university_api.delete_discipline(l_ids(1));
    select count(*) into l_n from disciplines where discipline_id=l_ids(1);
    ok(l_n=0,'Allowed discipline DELETE removes selected course');
    select count(*) into l_n from grades where faculty_number=l_student;
    ok(l_n=2,'Allowed discipline DELETE retains two student grades');
    select count(*) into l_n from discipline_teachers where teacher_id=l_teacher;
    ok(l_n=2,'Allowed discipline DELETE retains two teacher courses');
    rejects('begin university_api.delete_discipline('||l_ids(2)||'); end;',
        -20041,'Teacher cannot lose his second discipline');
    select count(*) into l_n from disciplines d join curriculum c on c.discipline_id=d.discipline_id join grades g on g.curriculum_id=c.curriculum_id
        where d.discipline_id=l_ids(2) and g.faculty_number=l_student;
    ok(l_n=1,'Rejected second-course DELETE restores related rows');
    university_api.delete_student(l_student);
    select (select count(*) from students where faculty_number=l_student)+
        (select count(*) from grades where faculty_number=l_student) into l_n from dual;
    ok(l_n=0,'Student DELETE removes only its dependent grade rows');
    university_api.assign_teacher(l_ids(2),l_original_teacher,p_specialty=>1);
    university_api.assign_teacher(l_ids(3),l_original_teacher,p_specialty=>1);
    university_api.delete_teacher(l_teacher);
    select (select count(*) from teachers where teacher_id=l_teacher)+
        (select count(*) from discipline_teachers where teacher_id=l_teacher) into l_n from dual;
    select count(*) into l_sem from disciplines where discipline_id in(l_ids(2),l_ids(3));
    ok(l_n=0 and l_sem=2,'Teacher DELETE preserves courses with another teacher');
    rollback to crud_validation_start;
    university_api.validate_rules;
    ok(core_counts=l_base and not university_api.write_allowed,'Baseline restored and write guard closed');
    if l_checks<>20 then raise_application_error(-20812,'Expected exactly 20 CRUD safety checks.'); end if;
    dbms_output.put_line('CRUD_VALIDATION_PASSED: 20 checks');
exception when others then rollback to crud_validation_start; raise;
end;
/


declare n number;l_label study_years.year_label%type;
begin
 select count(*) into n from study_years where study_year_no=1 and year_label='TX_CHECK_18';
 if n<>1 then raise_application_error(-20398,'Demo lost earlier pending work: 19_crud_validation.sql/success');end if;
 dbms_output.put_line('TX_PASS|19_crud_validation.sql|success|earlier_pending_work_kept');
 rollback to transaction_case_start;
 select year_label into l_label from study_years where study_year_no=1;
 if l_label<>:tx_previous_label then raise_application_error(-20398,'Demo committed the caller transaction: 19_crud_validation.sql/success');end if;
 dbms_output.put_line('TX_PASS|19_crud_validation.sql|success|not_committed_and_restored');
exception when others then rollback to transaction_suite_start;raise;
end;
/


prompt TRANSACTION_CASE|19_crud_validation.sql|injected_failure
savepoint transaction_case_start;
begin
 select year_label into :tx_previous_label from study_years where study_year_no=1;
 update study_years set year_label='TX_CHECK_19' where study_year_no=1;
end;
/

-- Negative/atomicity checks for the four new DELETE operations.
-- Own fixtures only; no COMMIT; all test changes are rolled back.
set define off
set serveroutput on size unlimited
whenever sqlerror continue none
declare
    l_checks pls_integer:=0;
    l_student varchar2(20):='CRUD_FAIL_'||substr(rawtohex(sys_guid()),1,10);
    l_inputs university_api.t_discipline_list;
    l_grades university_api.t_grade_list;
    l_ids sys.odcinumberlist;
    l_teacher number; l_original_teacher number;
    l_title number; l_specialty number; l_year number; l_sem number;
    l_n number; l_name varchar2(60); l_base varchar2(200);
    procedure ok(p_test boolean,p_message varchar2) is
    begin
        if p_test is null or not p_test then raise_application_error(-20811,p_message); end if;
        l_checks:=l_checks+1; dbms_output.put_line('PASS: '||p_message);
    end;
    procedure rejects(p_sql varchar2,p_code number,p_message varchar2) is
        l_actual number:=0;
    begin
        begin execute immediate p_sql; exception when others then l_actual:=sqlcode; end;
        ok(l_actual=p_code,p_message||' (SQLCODE '||l_actual||')');
    end;
    function core_counts return varchar2 is r varchar2(200);
    begin
        select (select count(*) from students)||'/'||(select count(*) from teachers)||'/'||
            (select count(*) from disciplines)||'/'||(select count(*) from grades)||'/'||
            (select count(*) from discipline_teachers)||'/'||(select count(*) from curriculum) into r from dual;
        return r;
    end;
begin
    if user<>'UNIVERSITY_PROJECT' then raise_application_error(-20000,'Use UNIVERSITY_PROJECT.'); end if;
    savepoint crud_validation_start;
 raise_application_error(-20399,'Injected demo failure');

    lock table students,teachers,disciplines,curriculum,discipline_teachers,grades in exclusive mode nowait;
    l_base:=core_counts;
    rejects('begin university_api.delete_student('''||l_student||'''); end;',-20043,'Missing student rejected');
    rejects('begin university_api.delete_teacher(-1); end;',-20045,'Missing teacher rejected');
    rejects('begin university_api.delete_discipline(-1); end;',-20046,'Missing discipline rejected');
    rejects('begin university_api.delete_grade('''||l_student||''',-1); end;',-20141,'Missing student curriculum rejected');
    rejects('delete from grades where faculty_number='''||l_student||'''',-20020,'Direct DELETE guard stays active');
    select min(title_id) into l_title from academic_titles;
    select min(specialty_id) into l_specialty from specialties;
    select min(study_year_no) into l_year from study_years;
    select min(semester_no) into l_sem from semesters;
    select min(teacher_id) into l_original_teacher from teachers;
    for i in 1..3 loop
        l_inputs(i).discipline_name:='CRUD delete fixture '||i;
        l_inputs(i).semester_no:=l_sem;l_inputs(i).specialty_id:=l_specialty;
    end loop;
    university_api.create_teacher('CRUD',null,'Delete fixture',l_title,'+359000009990',
        'crud.delete@university.example',l_inputs,l_teacher,l_ids);
    for i in 1..2 loop
        l_grades(i).discipline_id:=l_ids(i); l_grades(i).grade_value:=5;
        l_grades(i).grade_date:=date '2026-10-13';
    end loop;
    university_api.create_student(l_student,'CRUD',null,'Delete fixture',l_specialty,l_year,
        'crud.delete.student@university.example',l_grades);
    university_api.update_student(l_student,'Prior change',null,'Delete fixture',l_specialty,l_year,
        'crud.delete.student@university.example');
    rejects('begin university_api.delete_grade('''||l_student||''','||l_ids(1)||'); end;',
        -20042,'Student cannot lose his second grade');
    select count(*) into l_n from grades where faculty_number=l_student;
    ok(l_n=2,'Failed grade DELETE preserves both grades');
    select first_name into l_name from students where faculty_number=l_student;
    ok(l_name='Prior change','Failed operation keeps caller prior changes');
    rejects('begin university_api.delete_discipline('||l_ids(1)||'); end;',
        -20042,'Discipline DELETE checks affected students');
    select count(*) into l_n from disciplines d join curriculum c on c.discipline_id=d.discipline_id join discipline_teachers dt on dt.curriculum_id=c.curriculum_id
        join grades g on g.curriculum_id=c.curriculum_id
        where d.discipline_id=l_ids(1) and dt.teacher_id=l_teacher and g.faculty_number=l_student;
    ok(l_n=1,'Failed discipline DELETE restores course, assignment and grade');
    rejects('begin university_api.delete_teacher('||l_teacher||'); end;',
        -2292,'Teacher referenced by grades cannot be deleted');
    select count(*) into l_n from discipline_teachers where teacher_id=l_teacher;
    ok(l_n=3,'Failed teacher DELETE restores all assignments');
    university_api.set_grade(l_student,l_ids(3),6,date '2026-10-13');
    university_api.delete_discipline(l_ids(1));
    select count(*) into l_n from disciplines where discipline_id=l_ids(1);
    ok(l_n=0,'Allowed discipline DELETE removes selected course');
    select count(*) into l_n from grades where faculty_number=l_student;
    ok(l_n=2,'Allowed discipline DELETE retains two student grades');
    select count(*) into l_n from discipline_teachers where teacher_id=l_teacher;
    ok(l_n=2,'Allowed discipline DELETE retains two teacher courses');
    rejects('begin university_api.delete_discipline('||l_ids(2)||'); end;',
        -20041,'Teacher cannot lose his second discipline');
    select count(*) into l_n from disciplines d join curriculum c on c.discipline_id=d.discipline_id join grades g on g.curriculum_id=c.curriculum_id
        where d.discipline_id=l_ids(2) and g.faculty_number=l_student;
    ok(l_n=1,'Rejected second-course DELETE restores related rows');
    university_api.delete_student(l_student);
    select (select count(*) from students where faculty_number=l_student)+
        (select count(*) from grades where faculty_number=l_student) into l_n from dual;
    ok(l_n=0,'Student DELETE removes only its dependent grade rows');
    university_api.assign_teacher(l_ids(2),l_original_teacher,p_specialty=>1);
    university_api.assign_teacher(l_ids(3),l_original_teacher,p_specialty=>1);
    university_api.delete_teacher(l_teacher);
    select (select count(*) from teachers where teacher_id=l_teacher)+
        (select count(*) from discipline_teachers where teacher_id=l_teacher) into l_n from dual;
    select count(*) into l_sem from disciplines where discipline_id in(l_ids(2),l_ids(3));
    ok(l_n=0 and l_sem=2,'Teacher DELETE preserves courses with another teacher');
    rollback to crud_validation_start;
    university_api.validate_rules;
    ok(core_counts=l_base and not university_api.write_allowed,'Baseline restored and write guard closed');
    if l_checks<>20 then raise_application_error(-20812,'Expected exactly 20 CRUD safety checks.'); end if;
    dbms_output.put_line('CRUD_VALIDATION_PASSED: 20 checks');
exception when others then rollback to crud_validation_start; raise;
end;
/


declare n number;l_label study_years.year_label%type;
begin
 select count(*) into n from study_years where study_year_no=1 and year_label='TX_CHECK_19';
 if n<>1 then raise_application_error(-20398,'Demo lost earlier pending work: 19_crud_validation.sql/injected_failure');end if;
 dbms_output.put_line('TX_PASS|19_crud_validation.sql|injected_failure|earlier_pending_work_kept');
 rollback to transaction_case_start;
 select year_label into l_label from study_years where study_year_no=1;
 if l_label<>:tx_previous_label then raise_application_error(-20398,'Demo committed the caller transaction: 19_crud_validation.sql/injected_failure');end if;
 dbms_output.put_line('TX_PASS|19_crud_validation.sql|injected_failure|not_committed_and_restored');
exception when others then rollback to transaction_suite_start;raise;
end;
/


prompt TRANSACTION_CASE|22_grade_teacher_validation.sql|success
savepoint transaction_case_start;
begin
 select year_label into :tx_previous_label from study_years where study_year_no=1;
 update study_years set year_label='TX_CHECK_20' where study_year_no=1;
end;
/

-- Structural and data-integrity checks complementing real-login JDBC tests.
set define off
set serveroutput on size unlimited
whenever sqlerror continue none
declare
 n number; passed number:=0; before_xml clob; after_xml clob; code number;
 procedure ok(test boolean,message varchar2) is
 begin
  if test is null or not test then raise_application_error(-20120,message);end if;
  passed:=passed+1;dbms_output.put_line('PASS: '||message);
 end;
begin
 savepoint grade_teacher_validation;
 select count(*) into n from user_tab_columns where table_name='GRADES' and column_name='TEACHER_ID' and nullable='N';
 ok(n=1,'GRADES.teacher_id is mandatory');
 select count(*) into n from user_constraints where table_name='GRADES' and constraint_name='GRADES_ASSIGNMENT_FK' and status='ENABLED' and validated='VALIDATED';
 ok(n=1,'Composite assignment FK is enabled and validated');
 select count(*) into n from user_cons_columns where constraint_name='GRADES_ASSIGNMENT_FK'
 and ((column_name='CURRICULUM_ID' and position=1) or (column_name='TEACHER_ID' and position=2));
 ok(n=2,'Composite FK column order is discipline then teacher');
 select count(*) into n from user_constraints fk join user_constraints pk on pk.constraint_name=fk.r_constraint_name
 where fk.constraint_name='GRADES_ASSIGNMENT_FK' and pk.table_name='DISCIPLINE_TEACHERS';
 ok(n=1,'FK points to DISCIPLINE_TEACHERS, not just TEACHERS');
 select count(*) into n from user_cons_columns where constraint_name='GRADES_PK'
 and ((column_name='FACULTY_NUMBER' and position=1) or(column_name='CURRICULUM_ID' and position=2));
 ok(n=2,'One grade per student-course remains the primary key');
 select count(*) into n from user_cons_columns where constraint_name='GRADES_PK' and column_name='TEACHER_ID';
 ok(n=0,'Teacher is not added to the grade primary key');
 select count(*) into n from grades g where not exists(select 1 from discipline_teachers dt where dt.curriculum_id=g.curriculum_id and dt.teacher_id=g.teacher_id);
 ok(n=0,'Every grade belongs to a valid teaching assignment');
 select count(*) into n from grades;
 ok(n=64,'All sixty-four sample grades retained');
 select count(*) into n from v_academic_report;
 ok(n=64,'Academic report still has one row per grade');
 select count(*) into n from v_academic_report where grading_teacher_id is null or grading_teacher_name is null;
 ok(n=0,'Academic report identifies the grading teacher');
 select count(*) into n from user_objects where status<>'VALID';
 ok(n=0,'All schema objects are valid');
 select count(*) into n from user_errors;
 ok(n=0,'No compilation errors');
 before_xml:=dbms_xmlgen.getxml('select * from grades order by faculty_number,curriculum_id');
 code:=0;
 begin university_api.set_grade('00010001',1,4,date '2026-10-20',3);exception when others then code:=sqlcode;end;
 ok(code=-20176,'Even the owner API cannot reattribute an existing grade');
 code:=0;
 begin university_api.unassign_teacher(1,1,p_specialty=>1);exception when others then code:=sqlcode;end;
 ok(code=-2292,'Assignment referenced by grades cannot be removed');
 after_xml:=dbms_xmlgen.getxml('select * from grades order by faculty_number,curriculum_id');
 ok(dbms_lob.compare(before_xml,after_xml)=0,'Rejected operations preserve all grade values, dates and authors');
 ok(not university_api.write_allowed,'Write guard is closed after rejected operations');
 rollback to grade_teacher_validation;
 dbms_output.put_line('GRADE_TEACHER_VALIDATION_PASSED: '||passed||' checks');
exception when others then rollback to grade_teacher_validation;raise;
end;
/


declare n number;l_label study_years.year_label%type;
begin
 select count(*) into n from study_years where study_year_no=1 and year_label='TX_CHECK_20';
 if n<>1 then raise_application_error(-20398,'Demo lost earlier pending work: 22_grade_teacher_validation.sql/success');end if;
 dbms_output.put_line('TX_PASS|22_grade_teacher_validation.sql|success|earlier_pending_work_kept');
 rollback to transaction_case_start;
 select year_label into l_label from study_years where study_year_no=1;
 if l_label<>:tx_previous_label then raise_application_error(-20398,'Demo committed the caller transaction: 22_grade_teacher_validation.sql/success');end if;
 dbms_output.put_line('TX_PASS|22_grade_teacher_validation.sql|success|not_committed_and_restored');
exception when others then rollback to transaction_suite_start;raise;
end;
/


prompt TRANSACTION_CASE|22_grade_teacher_validation.sql|injected_failure
savepoint transaction_case_start;
begin
 select year_label into :tx_previous_label from study_years where study_year_no=1;
 update study_years set year_label='TX_CHECK_21' where study_year_no=1;
end;
/

-- Structural and data-integrity checks complementing real-login JDBC tests.
set define off
set serveroutput on size unlimited
whenever sqlerror continue none
declare
 n number; passed number:=0; before_xml clob; after_xml clob; code number;
 procedure ok(test boolean,message varchar2) is
 begin
  if test is null or not test then raise_application_error(-20120,message);end if;
  passed:=passed+1;dbms_output.put_line('PASS: '||message);
 end;
begin
 savepoint grade_teacher_validation;
 raise_application_error(-20399,'Injected demo failure');

 select count(*) into n from user_tab_columns where table_name='GRADES' and column_name='TEACHER_ID' and nullable='N';
 ok(n=1,'GRADES.teacher_id is mandatory');
 select count(*) into n from user_constraints where table_name='GRADES' and constraint_name='GRADES_ASSIGNMENT_FK' and status='ENABLED' and validated='VALIDATED';
 ok(n=1,'Composite assignment FK is enabled and validated');
 select count(*) into n from user_cons_columns where constraint_name='GRADES_ASSIGNMENT_FK'
 and ((column_name='CURRICULUM_ID' and position=1) or (column_name='TEACHER_ID' and position=2));
 ok(n=2,'Composite FK column order is discipline then teacher');
 select count(*) into n from user_constraints fk join user_constraints pk on pk.constraint_name=fk.r_constraint_name
 where fk.constraint_name='GRADES_ASSIGNMENT_FK' and pk.table_name='DISCIPLINE_TEACHERS';
 ok(n=1,'FK points to DISCIPLINE_TEACHERS, not just TEACHERS');
 select count(*) into n from user_cons_columns where constraint_name='GRADES_PK'
 and ((column_name='FACULTY_NUMBER' and position=1) or(column_name='CURRICULUM_ID' and position=2));
 ok(n=2,'One grade per student-course remains the primary key');
 select count(*) into n from user_cons_columns where constraint_name='GRADES_PK' and column_name='TEACHER_ID';
 ok(n=0,'Teacher is not added to the grade primary key');
 select count(*) into n from grades g where not exists(select 1 from discipline_teachers dt where dt.curriculum_id=g.curriculum_id and dt.teacher_id=g.teacher_id);
 ok(n=0,'Every grade belongs to a valid teaching assignment');
 select count(*) into n from grades;
 ok(n=64,'All sixty-four sample grades retained');
 select count(*) into n from v_academic_report;
 ok(n=64,'Academic report still has one row per grade');
 select count(*) into n from v_academic_report where grading_teacher_id is null or grading_teacher_name is null;
 ok(n=0,'Academic report identifies the grading teacher');
 select count(*) into n from user_objects where status<>'VALID';
 ok(n=0,'All schema objects are valid');
 select count(*) into n from user_errors;
 ok(n=0,'No compilation errors');
 before_xml:=dbms_xmlgen.getxml('select * from grades order by faculty_number,curriculum_id');
 code:=0;
 begin university_api.set_grade('00010001',1,4,date '2026-10-20',3);exception when others then code:=sqlcode;end;
 ok(code=-20176,'Even the owner API cannot reattribute an existing grade');
 code:=0;
 begin university_api.unassign_teacher(1,1,p_specialty=>1);exception when others then code:=sqlcode;end;
 ok(code=-2292,'Assignment referenced by grades cannot be removed');
 after_xml:=dbms_xmlgen.getxml('select * from grades order by faculty_number,curriculum_id');
 ok(dbms_lob.compare(before_xml,after_xml)=0,'Rejected operations preserve all grade values, dates and authors');
 ok(not university_api.write_allowed,'Write guard is closed after rejected operations');
 rollback to grade_teacher_validation;
 dbms_output.put_line('GRADE_TEACHER_VALIDATION_PASSED: '||passed||' checks');
exception when others then rollback to grade_teacher_validation;raise;
end;
/


declare n number;l_label study_years.year_label%type;
begin
 select count(*) into n from study_years where study_year_no=1 and year_label='TX_CHECK_21';
 if n<>1 then raise_application_error(-20398,'Demo lost earlier pending work: 22_grade_teacher_validation.sql/injected_failure');end if;
 dbms_output.put_line('TX_PASS|22_grade_teacher_validation.sql|injected_failure|earlier_pending_work_kept');
 rollback to transaction_case_start;
 select year_label into l_label from study_years where study_year_no=1;
 if l_label<>:tx_previous_label then raise_application_error(-20398,'Demo committed the caller transaction: 22_grade_teacher_validation.sql/injected_failure');end if;
 dbms_output.put_line('TX_PASS|22_grade_teacher_validation.sql|injected_failure|not_committed_and_restored');
exception when others then rollback to transaction_suite_start;raise;
end;
/


prompt TRANSACTION_CASE|23_curriculum_validation.sql|success
savepoint transaction_case_start;
begin
 select year_label into :tx_previous_label from study_years where study_year_no=1;
 update study_years set year_label='TX_CHECK_22' where study_year_no=1;
end;
/

set define off
set serveroutput on size unlimited
whenever sqlerror continue none
declare
 n number; checks number:=0; a number;b number;d number;t number;sit number;kst number;code number;
 procedure ok(test boolean,msg varchar2) is
 begin
  if test is null or not test then raise_application_error(-20160,msg);end if;
  checks:=checks+1;dbms_output.put_line('PASS: '||msg);
 end;
begin
 savepoint curriculum_validation;
 select count(*) into n from user_tables;ok(n=11,'Eleven normalized tables');
 select count(*) into n from user_tab_columns where table_name in(select table_name from user_tables);ok(n=41,'Forty-one physical columns');
 select count(*) into n from user_constraints where constraint_type='R';ok(n=12,'Twelve foreign keys');
 select count(*) into n from user_tab_columns where table_name='DISCIPLINES' and column_name='SEMESTER_NO';ok(n=0,'Semester removed from catalogue');
 select count(*) into n from user_tab_columns where table_name in('GRADES','DISCIPLINE_TEACHERS') and column_name='DISCIPLINE_ID';ok(n=0,'No redundant catalogue discipline column in grades or assignments');
 select count(*) into n from user_objects where status<>'VALID';ok(n=0,'All objects valid');
 select count(*) into n from user_errors;ok(n=0,'No compilation errors');
 select count(*) into n from grades;ok(n=64,'Original 60 grades plus four fictional example grades');
 select count(*) into n from students;ok(n=20,'Original 18 students plus SIT/KST examples');
 select count(*) into n from v_academic_report;ok(n=64,'Exactly one report row per grade');
 select min(discipline_id) into d from disciplines where discipline_name=unistr('\0421\0410');
 select min(specialty_id) into sit from specialties where specialty_name=unistr('\0421\0418\0422');
 select min(specialty_id) into kst from specialties where specialty_name=unistr('\041a\0421\0422');
 select curriculum_id into a from curriculum where specialty_id=sit and discipline_id=d and semester_no=6;
 select curriculum_id into b from curriculum where specialty_id=kst and discipline_id=d and semester_no=4;
 ok(a<>b,'One SA catalogue course has distinct SIT/6 and KST/4 curricula');
 select count(*) into n from discipline_teachers where teacher_id=1 and curriculum_id in(a,b);ok(n=2,'Same teacher teaches SA in both specialty semesters');
 select count(*) into n from discipline_teachers where teacher_id=2 and curriculum_id=a;ok(n=0,'KST co-teacher has no SIT authorization');
 select count(*) into n from grades g join curriculum c on c.curriculum_id=g.curriculum_id join students s on s.faculty_number=g.faculty_number where c.specialty_id<>s.specialty_id;
 ok(n=0,'Every grade curriculum matches the student specialty');
 select count(*) into n from grades g where not exists(select 1 from discipline_teachers dt where dt.curriculum_id=g.curriculum_id and dt.teacher_id=g.teacher_id);
 ok(n=0,'Every grade points to its authorized teaching assignment');
 code:=0;begin university_api.set_curriculum_grade('SIT-DEMO',b,4,date '2026-10-20',1);exception when others then code:=sqlcode;end;
 ok(code=-20140,'Owner API also rejects a curriculum from another specialty');
 code:=0;begin university_api.add_curriculum(sit,d,4,1,t);exception when others then code:=sqlcode;end;
 ok(code=-1,'One catalogue discipline occurs once per specialty curriculum');
 code:=0;begin university_api.update_student('SIT-DEMO','Demo',null,'SIT',kst,3,'sit.demo@university.example');exception when others then code:=sqlcode;end;
 ok(code=-20140,'Specialty change cannot leave grades in the previous specialty');
 select semester_no into n from curriculum where curriculum_id=a;ok(n=6,'Failed changes retain SIT semester six');
 university_api.update_curriculum(a,5);select semester_no into n from curriculum where curriculum_id=b;ok(n=4,'Changing SIT semester never changes KST');
 rollback to curriculum_validation;
 select semester_no into n from curriculum where curriculum_id=a;ok(n=6,'Caller rollback restores the SIT semester');
 select count(*) into n from teachers t where (select count(distinct c.discipline_id) from discipline_teachers dt join curriculum c on c.curriculum_id=dt.curriculum_id where dt.teacher_id=t.teacher_id)<2;
 ok(n=0,'Teacher minimum counts distinct courses, not specialty assignments');
 select count(*) into n from curriculum c where not exists(select 1 from discipline_teachers dt where dt.curriculum_id=c.curriculum_id);
 ok(n=0,'Every curriculum entry has a teacher');
 select count(*) into n from students s where(select count(*) from grades g where g.faculty_number=s.faculty_number)<2;
 ok(n=0,'Every student retains two or more grades');
 ok(not university_api.write_allowed,'Write guard closed after failures');
 dbms_output.put_line('CURRICULUM_VALIDATION_PASSED: '||checks||' checks');
exception when others then rollback to curriculum_validation;raise;
end;
/


declare n number;l_label study_years.year_label%type;
begin
 select count(*) into n from study_years where study_year_no=1 and year_label='TX_CHECK_22';
 if n<>1 then raise_application_error(-20398,'Demo lost earlier pending work: 23_curriculum_validation.sql/success');end if;
 dbms_output.put_line('TX_PASS|23_curriculum_validation.sql|success|earlier_pending_work_kept');
 rollback to transaction_case_start;
 select year_label into l_label from study_years where study_year_no=1;
 if l_label<>:tx_previous_label then raise_application_error(-20398,'Demo committed the caller transaction: 23_curriculum_validation.sql/success');end if;
 dbms_output.put_line('TX_PASS|23_curriculum_validation.sql|success|not_committed_and_restored');
exception when others then rollback to transaction_suite_start;raise;
end;
/


prompt TRANSACTION_CASE|23_curriculum_validation.sql|injected_failure
savepoint transaction_case_start;
begin
 select year_label into :tx_previous_label from study_years where study_year_no=1;
 update study_years set year_label='TX_CHECK_23' where study_year_no=1;
end;
/

set define off
set serveroutput on size unlimited
whenever sqlerror continue none
declare
 n number; checks number:=0; a number;b number;d number;t number;sit number;kst number;code number;
 procedure ok(test boolean,msg varchar2) is
 begin
  if test is null or not test then raise_application_error(-20160,msg);end if;
  checks:=checks+1;dbms_output.put_line('PASS: '||msg);
 end;
begin
 savepoint curriculum_validation;
 raise_application_error(-20399,'Injected demo failure');

 select count(*) into n from user_tables;ok(n=11,'Eleven normalized tables');
 select count(*) into n from user_tab_columns where table_name in(select table_name from user_tables);ok(n=41,'Forty-one physical columns');
 select count(*) into n from user_constraints where constraint_type='R';ok(n=12,'Twelve foreign keys');
 select count(*) into n from user_tab_columns where table_name='DISCIPLINES' and column_name='SEMESTER_NO';ok(n=0,'Semester removed from catalogue');
 select count(*) into n from user_tab_columns where table_name in('GRADES','DISCIPLINE_TEACHERS') and column_name='DISCIPLINE_ID';ok(n=0,'No redundant catalogue discipline column in grades or assignments');
 select count(*) into n from user_objects where status<>'VALID';ok(n=0,'All objects valid');
 select count(*) into n from user_errors;ok(n=0,'No compilation errors');
 select count(*) into n from grades;ok(n=64,'Original 60 grades plus four fictional example grades');
 select count(*) into n from students;ok(n=20,'Original 18 students plus SIT/KST examples');
 select count(*) into n from v_academic_report;ok(n=64,'Exactly one report row per grade');
 select min(discipline_id) into d from disciplines where discipline_name=unistr('\0421\0410');
 select min(specialty_id) into sit from specialties where specialty_name=unistr('\0421\0418\0422');
 select min(specialty_id) into kst from specialties where specialty_name=unistr('\041a\0421\0422');
 select curriculum_id into a from curriculum where specialty_id=sit and discipline_id=d and semester_no=6;
 select curriculum_id into b from curriculum where specialty_id=kst and discipline_id=d and semester_no=4;
 ok(a<>b,'One SA catalogue course has distinct SIT/6 and KST/4 curricula');
 select count(*) into n from discipline_teachers where teacher_id=1 and curriculum_id in(a,b);ok(n=2,'Same teacher teaches SA in both specialty semesters');
 select count(*) into n from discipline_teachers where teacher_id=2 and curriculum_id=a;ok(n=0,'KST co-teacher has no SIT authorization');
 select count(*) into n from grades g join curriculum c on c.curriculum_id=g.curriculum_id join students s on s.faculty_number=g.faculty_number where c.specialty_id<>s.specialty_id;
 ok(n=0,'Every grade curriculum matches the student specialty');
 select count(*) into n from grades g where not exists(select 1 from discipline_teachers dt where dt.curriculum_id=g.curriculum_id and dt.teacher_id=g.teacher_id);
 ok(n=0,'Every grade points to its authorized teaching assignment');
 code:=0;begin university_api.set_curriculum_grade('SIT-DEMO',b,4,date '2026-10-20',1);exception when others then code:=sqlcode;end;
 ok(code=-20140,'Owner API also rejects a curriculum from another specialty');
 code:=0;begin university_api.add_curriculum(sit,d,4,1,t);exception when others then code:=sqlcode;end;
 ok(code=-1,'One catalogue discipline occurs once per specialty curriculum');
 code:=0;begin university_api.update_student('SIT-DEMO','Demo',null,'SIT',kst,3,'sit.demo@university.example');exception when others then code:=sqlcode;end;
 ok(code=-20140,'Specialty change cannot leave grades in the previous specialty');
 select semester_no into n from curriculum where curriculum_id=a;ok(n=6,'Failed changes retain SIT semester six');
 university_api.update_curriculum(a,5);select semester_no into n from curriculum where curriculum_id=b;ok(n=4,'Changing SIT semester never changes KST');
 rollback to curriculum_validation;
 select semester_no into n from curriculum where curriculum_id=a;ok(n=6,'Caller rollback restores the SIT semester');
 select count(*) into n from teachers t where (select count(distinct c.discipline_id) from discipline_teachers dt join curriculum c on c.curriculum_id=dt.curriculum_id where dt.teacher_id=t.teacher_id)<2;
 ok(n=0,'Teacher minimum counts distinct courses, not specialty assignments');
 select count(*) into n from curriculum c where not exists(select 1 from discipline_teachers dt where dt.curriculum_id=c.curriculum_id);
 ok(n=0,'Every curriculum entry has a teacher');
 select count(*) into n from students s where(select count(*) from grades g where g.faculty_number=s.faculty_number)<2;
 ok(n=0,'Every student retains two or more grades');
 ok(not university_api.write_allowed,'Write guard closed after failures');
 dbms_output.put_line('CURRICULUM_VALIDATION_PASSED: '||checks||' checks');
exception when others then rollback to curriculum_validation;raise;
end;
/


declare n number;l_label study_years.year_label%type;
begin
 select count(*) into n from study_years where study_year_no=1 and year_label='TX_CHECK_23';
 if n<>1 then raise_application_error(-20398,'Demo lost earlier pending work: 23_curriculum_validation.sql/injected_failure');end if;
 dbms_output.put_line('TX_PASS|23_curriculum_validation.sql|injected_failure|earlier_pending_work_kept');
 rollback to transaction_case_start;
 select year_label into l_label from study_years where study_year_no=1;
 if l_label<>:tx_previous_label then raise_application_error(-20398,'Demo committed the caller transaction: 23_curriculum_validation.sql/injected_failure');end if;
 dbms_output.put_line('TX_PASS|23_curriculum_validation.sql|injected_failure|not_committed_and_restored');
exception when others then rollback to transaction_suite_start;raise;
end;
/


prompt TRANSACTION_CASE|27_academic_year_validation.sql|success
savepoint transaction_case_start;
begin
 select year_label into :tx_previous_label from study_years where study_year_no=1;
 update study_years set year_label='TX_CHECK_24' where study_year_no=1;
end;
/

-- Year-aware appointment and grade integrity; all fixtures roll back.
set define off
set serveroutput on size unlimited
whenever sqlerror continue none
declare
 n number;checks number:=0;c number;c2 number;d number;v number;before_g clob;before_dt clob;after_xml clob;
 procedure ok(b boolean,msg varchar2) is begin
  if b is null or not b then raise_application_error(-20190,msg);end if;
  checks:=checks+1;dbms_output.put_line('PASS: '||msg);
 end;
 procedure rejects(s varchar2,wanted number,msg varchar2) is actual number:=0;
 begin begin execute immediate s;exception when others then actual:=sqlcode;end;
  ok(actual=wanted,msg||' (expected '||wanted||', actual '||actual||')');
 end;
begin
 savepoint academic_year_test;
 before_g:=dbms_xmlgen.getxml('select * from grades order by faculty_number,curriculum_id');
 before_dt:=dbms_xmlgen.getxml('select * from discipline_teachers order by curriculum_id,teacher_id,academic_year');
 select count(*) into n from user_tab_columns where table_name in('GRADES','DISCIPLINE_TEACHERS') and column_name='ACADEMIC_YEAR' and nullable='N';ok(n=2,'Academic year is mandatory in both tables');
 select count(*) into n from user_cons_columns where constraint_name='DISCIPLINE_TEACHERS_PK' and ((column_name='CURRICULUM_ID' and position=1) or(column_name='TEACHER_ID' and position=2) or(column_name='ACADEMIC_YEAR' and position=3));ok(n=3,'Appointment primary key includes academic year');
 select count(*) into n from user_cons_columns where constraint_name='GRADES_ASSIGNMENT_FK' and column_name='ACADEMIC_YEAR' and position=3;ok(n=1,'Grade FK includes the appointment year');
 select count(*) into n from user_cons_columns where constraint_name='GRADES_PK';ok(n=2,'One current student-course grade remains the primary key');
 select count(*) into n from grades where academic_year=2025;ok(n=60,'Sixty original grades belong to 2025/2026');
 select count(*) into n from grades where academic_year=2026;ok(n=4,'Four SIT/KST example grades belong to 2026/2027');
 select count(*) into n from discipline_teachers where academic_year=2025;ok(n=48,'Original specialty appointments retained in 2025/2026');
 select count(*) into n from discipline_teachers where academic_year=2026;ok(n=6,'Six SIT/KST appointments retained in 2026/2027');
 select discipline_id into d from disciplines where discipline_name=unistr('\041c\0430\0442\0435\043c\0430\0442\0438\043a\0430');
 c:=university_api.curriculum_for('00010001',d);
 select discipline_count into v from v_teacher_ranking where teacher_id=1;
 select curriculum_id into c2 from curriculum where specialty_id=1 and discipline_id=2;
 university_api.assign_teacher_year(1,2027,sys.odcinumberlist(c,c2));
 select count(*) into n from discipline_teachers where curriculum_id=c and teacher_id=1 and academic_year in(2025,2027);ok(n=2,'Same teacher and course may have different academic years');
 select discipline_count into n from v_teacher_ranking where teacher_id=1;ok(n=v,'Teaching the same course in another year does not inflate distinct-course ranking');
 rejects('begin university_api.assign_curriculum_teacher('||c||',1,2025);end;',-1,'Duplicate teacher-course-year rejected');
 rejects('begin university_api.assign_curriculum_teacher('||c||',1,2026.5);end;',-2290,'Fractional academic year rejected without rounding');
 rejects('begin university_api.assign_curriculum_teacher('||c||',1,1899);end;',-2290,'Out-of-range academic year rejected');
 rejects('begin university_api.assign_curriculum_teacher('||c||',6);end;',-20171,'Ambiguous year must be specified explicitly');
 university_api.unassign_teacher_year(1,2027);
 university_api.assign_teacher_year(2,2027,sys.odcinumberlist(c,c2));
 select count(*) into n from discipline_teachers where curriculum_id=c and teacher_id=2 and academic_year=2027;ok(n=1,'Future-year bundle can be reassigned without modifying historical appointments');
 select count(*) into n from discipline_teachers where curriculum_id=c and teacher_id=1 and academic_year=2025;ok(n=1,'Replacement preserves historical teacher appointment');
 select count(*) into n from grades where faculty_number='00010001' and curriculum_id=c and academic_year=2025 and teacher_id=1;ok(n=1,'Historical grade retains its year and teacher');
 select teacher_count into n from v_academic_report where faculty_number='00010001' and curriculum_id=c;ok(n=2,'Historical report excludes teachers from other academic years');
 select count(*) into n from v_academic_report;ok(n=64,'Multiple appointment years never duplicate academic rows');
 university_api.unassign_teacher_year(2,2027);
 select count(*) into n from discipline_teachers where curriculum_id=c and academic_year=2027;ok(n=0,'Delete removes only the selected year appointment');
 university_api.assign_curriculum_teacher(c,2,2026);
 rejects('begin university_api.set_grade(''00010001'','||d||',4,date ''2026-11-03'',2,2026);end;',-20172,'Existing grade cannot silently move into another academic year');
 rejects('begin university_api.set_grade(''00010007'','||d||',4,date ''2026-11-03'',1,2026);end;',-2291,'Owner cannot use a teacher appointed only in another year');
 university_api.set_grade('00010007',d,4,date '2026-11-03',2,2026);
 select count(*) into n from grades where faculty_number='00010007' and curriculum_id=c and academic_year=2026 and teacher_id=2;ok(n=1,'New-year grade references the new-year teacher');
 select teacher_count into n from v_academic_report where faculty_number='00010007' and curriculum_id=c;ok(n=1,'New-year report lists only new-year teachers');
 rejects('begin university_api.unassign_curriculum_teacher('||c||',2,2026);end;',-2292,'Appointment referenced by a grade is protected');
 rejects('begin university_api.delete_grade(''00010007'','||d||',2025);end;',-20172,'DELETE refuses a different academic year');
 university_api.delete_grade('00010007',d,2026);
 select count(*) into n from grades where faculty_number='00010007' and curriculum_id=c;ok(n=0,'Year-specific grade DELETE succeeds');
 rollback to academic_year_test;
 after_xml:=dbms_xmlgen.getxml('select * from grades order by faculty_number,curriculum_id');ok(dbms_lob.compare(before_g,after_xml)=0,'All grade rows and fields restored');
 after_xml:=dbms_xmlgen.getxml('select * from discipline_teachers order by curriculum_id,teacher_id,academic_year');ok(dbms_lob.compare(before_dt,after_xml)=0,'All appointment rows and fields restored');
 ok(not university_api.write_allowed,'Write guard closed after successful and rejected operations');
 dbms_output.put_line('ACADEMIC_YEAR_VALIDATION_PASSED: '||checks||' checks');
exception when others then rollback to academic_year_test;raise;
end;
/


declare n number;l_label study_years.year_label%type;
begin
 select count(*) into n from study_years where study_year_no=1 and year_label='TX_CHECK_24';
 if n<>1 then raise_application_error(-20398,'Demo lost earlier pending work: 27_academic_year_validation.sql/success');end if;
 dbms_output.put_line('TX_PASS|27_academic_year_validation.sql|success|earlier_pending_work_kept');
 rollback to transaction_case_start;
 select year_label into l_label from study_years where study_year_no=1;
 if l_label<>:tx_previous_label then raise_application_error(-20398,'Demo committed the caller transaction: 27_academic_year_validation.sql/success');end if;
 dbms_output.put_line('TX_PASS|27_academic_year_validation.sql|success|not_committed_and_restored');
exception when others then rollback to transaction_suite_start;raise;
end;
/


prompt TRANSACTION_CASE|27_academic_year_validation.sql|injected_failure
savepoint transaction_case_start;
begin
 select year_label into :tx_previous_label from study_years where study_year_no=1;
 update study_years set year_label='TX_CHECK_25' where study_year_no=1;
end;
/

-- Year-aware appointment and grade integrity; all fixtures roll back.
set define off
set serveroutput on size unlimited
whenever sqlerror continue none
declare
 n number;checks number:=0;c number;c2 number;d number;v number;before_g clob;before_dt clob;after_xml clob;
 procedure ok(b boolean,msg varchar2) is begin
  if b is null or not b then raise_application_error(-20190,msg);end if;
  checks:=checks+1;dbms_output.put_line('PASS: '||msg);
 end;
 procedure rejects(s varchar2,wanted number,msg varchar2) is actual number:=0;
 begin begin execute immediate s;exception when others then actual:=sqlcode;end;
  ok(actual=wanted,msg||' (expected '||wanted||', actual '||actual||')');
 end;
begin
 savepoint academic_year_test;
 raise_application_error(-20399,'Injected demo failure');

 before_g:=dbms_xmlgen.getxml('select * from grades order by faculty_number,curriculum_id');
 before_dt:=dbms_xmlgen.getxml('select * from discipline_teachers order by curriculum_id,teacher_id,academic_year');
 select count(*) into n from user_tab_columns where table_name in('GRADES','DISCIPLINE_TEACHERS') and column_name='ACADEMIC_YEAR' and nullable='N';ok(n=2,'Academic year is mandatory in both tables');
 select count(*) into n from user_cons_columns where constraint_name='DISCIPLINE_TEACHERS_PK' and ((column_name='CURRICULUM_ID' and position=1) or(column_name='TEACHER_ID' and position=2) or(column_name='ACADEMIC_YEAR' and position=3));ok(n=3,'Appointment primary key includes academic year');
 select count(*) into n from user_cons_columns where constraint_name='GRADES_ASSIGNMENT_FK' and column_name='ACADEMIC_YEAR' and position=3;ok(n=1,'Grade FK includes the appointment year');
 select count(*) into n from user_cons_columns where constraint_name='GRADES_PK';ok(n=2,'One current student-course grade remains the primary key');
 select count(*) into n from grades where academic_year=2025;ok(n=60,'Sixty original grades belong to 2025/2026');
 select count(*) into n from grades where academic_year=2026;ok(n=4,'Four SIT/KST example grades belong to 2026/2027');
 select count(*) into n from discipline_teachers where academic_year=2025;ok(n=48,'Original specialty appointments retained in 2025/2026');
 select count(*) into n from discipline_teachers where academic_year=2026;ok(n=6,'Six SIT/KST appointments retained in 2026/2027');
 select discipline_id into d from disciplines where discipline_name=unistr('\041c\0430\0442\0435\043c\0430\0442\0438\043a\0430');
 c:=university_api.curriculum_for('00010001',d);
 select discipline_count into v from v_teacher_ranking where teacher_id=1;
 select curriculum_id into c2 from curriculum where specialty_id=1 and discipline_id=2;
 university_api.assign_teacher_year(1,2027,sys.odcinumberlist(c,c2));
 select count(*) into n from discipline_teachers where curriculum_id=c and teacher_id=1 and academic_year in(2025,2027);ok(n=2,'Same teacher and course may have different academic years');
 select discipline_count into n from v_teacher_ranking where teacher_id=1;ok(n=v,'Teaching the same course in another year does not inflate distinct-course ranking');
 rejects('begin university_api.assign_curriculum_teacher('||c||',1,2025);end;',-1,'Duplicate teacher-course-year rejected');
 rejects('begin university_api.assign_curriculum_teacher('||c||',1,2026.5);end;',-2290,'Fractional academic year rejected without rounding');
 rejects('begin university_api.assign_curriculum_teacher('||c||',1,1899);end;',-2290,'Out-of-range academic year rejected');
 rejects('begin university_api.assign_curriculum_teacher('||c||',6);end;',-20171,'Ambiguous year must be specified explicitly');
 university_api.unassign_teacher_year(1,2027);
 university_api.assign_teacher_year(2,2027,sys.odcinumberlist(c,c2));
 select count(*) into n from discipline_teachers where curriculum_id=c and teacher_id=2 and academic_year=2027;ok(n=1,'Future-year bundle can be reassigned without modifying historical appointments');
 select count(*) into n from discipline_teachers where curriculum_id=c and teacher_id=1 and academic_year=2025;ok(n=1,'Replacement preserves historical teacher appointment');
 select count(*) into n from grades where faculty_number='00010001' and curriculum_id=c and academic_year=2025 and teacher_id=1;ok(n=1,'Historical grade retains its year and teacher');
 select teacher_count into n from v_academic_report where faculty_number='00010001' and curriculum_id=c;ok(n=2,'Historical report excludes teachers from other academic years');
 select count(*) into n from v_academic_report;ok(n=64,'Multiple appointment years never duplicate academic rows');
 university_api.unassign_teacher_year(2,2027);
 select count(*) into n from discipline_teachers where curriculum_id=c and academic_year=2027;ok(n=0,'Delete removes only the selected year appointment');
 university_api.assign_curriculum_teacher(c,2,2026);
 rejects('begin university_api.set_grade(''00010001'','||d||',4,date ''2026-11-03'',2,2026);end;',-20172,'Existing grade cannot silently move into another academic year');
 rejects('begin university_api.set_grade(''00010007'','||d||',4,date ''2026-11-03'',1,2026);end;',-2291,'Owner cannot use a teacher appointed only in another year');
 university_api.set_grade('00010007',d,4,date '2026-11-03',2,2026);
 select count(*) into n from grades where faculty_number='00010007' and curriculum_id=c and academic_year=2026 and teacher_id=2;ok(n=1,'New-year grade references the new-year teacher');
 select teacher_count into n from v_academic_report where faculty_number='00010007' and curriculum_id=c;ok(n=1,'New-year report lists only new-year teachers');
 rejects('begin university_api.unassign_curriculum_teacher('||c||',2,2026);end;',-2292,'Appointment referenced by a grade is protected');
 rejects('begin university_api.delete_grade(''00010007'','||d||',2025);end;',-20172,'DELETE refuses a different academic year');
 university_api.delete_grade('00010007',d,2026);
 select count(*) into n from grades where faculty_number='00010007' and curriculum_id=c;ok(n=0,'Year-specific grade DELETE succeeds');
 rollback to academic_year_test;
 after_xml:=dbms_xmlgen.getxml('select * from grades order by faculty_number,curriculum_id');ok(dbms_lob.compare(before_g,after_xml)=0,'All grade rows and fields restored');
 after_xml:=dbms_xmlgen.getxml('select * from discipline_teachers order by curriculum_id,teacher_id,academic_year');ok(dbms_lob.compare(before_dt,after_xml)=0,'All appointment rows and fields restored');
 ok(not university_api.write_allowed,'Write guard closed after successful and rejected operations');
 dbms_output.put_line('ACADEMIC_YEAR_VALIDATION_PASSED: '||checks||' checks');
exception when others then rollback to academic_year_test;raise;
end;
/


declare n number;l_label study_years.year_label%type;
begin
 select count(*) into n from study_years where study_year_no=1 and year_label='TX_CHECK_25';
 if n<>1 then raise_application_error(-20398,'Demo lost earlier pending work: 27_academic_year_validation.sql/injected_failure');end if;
 dbms_output.put_line('TX_PASS|27_academic_year_validation.sql|injected_failure|earlier_pending_work_kept');
 rollback to transaction_case_start;
 select year_label into l_label from study_years where study_year_no=1;
 if l_label<>:tx_previous_label then raise_application_error(-20398,'Demo committed the caller transaction: 27_academic_year_validation.sql/injected_failure');end if;
 dbms_output.put_line('TX_PASS|27_academic_year_validation.sql|injected_failure|not_committed_and_restored');
exception when others then rollback to transaction_suite_start;raise;
end;
/


prompt TRANSACTION_CASE|28_academic_year_demo.sql|success
savepoint transaction_case_start;
begin
 select year_label into :tx_previous_label from study_years where study_year_no=1;
 update study_years set year_label='TX_CHECK_26' where study_year_no=1;
end;
/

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


declare n number;l_label study_years.year_label%type;
begin
 select count(*) into n from study_years where study_year_no=1 and year_label='TX_CHECK_26';
 if n<>1 then raise_application_error(-20398,'Demo lost earlier pending work: 28_academic_year_demo.sql/success');end if;
 dbms_output.put_line('TX_PASS|28_academic_year_demo.sql|success|earlier_pending_work_kept');
 rollback to transaction_case_start;
 select year_label into l_label from study_years where study_year_no=1;
 if l_label<>:tx_previous_label then raise_application_error(-20398,'Demo committed the caller transaction: 28_academic_year_demo.sql/success');end if;
 dbms_output.put_line('TX_PASS|28_academic_year_demo.sql|success|not_committed_and_restored');
exception when others then rollback to transaction_suite_start;raise;
end;
/


prompt TRANSACTION_CASE|28_academic_year_demo.sql|injected_failure
savepoint transaction_case_start;
begin
 select year_label into :tx_previous_label from study_years where study_year_no=1;
 update study_years set year_label='TX_CHECK_27' where study_year_no=1;
end;
/

-- New academic year is assigned atomically to TWO distinct disciplines.
set define off
set serveroutput on size unlimited
whenever sqlerror continue none
declare courses sys.odcinumberlist;t number;
begin
 savepoint year_demo;
 raise_application_error(-20399,'Injected demo failure');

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


declare n number;l_label study_years.year_label%type;
begin
 select count(*) into n from study_years where study_year_no=1 and year_label='TX_CHECK_27';
 if n<>1 then raise_application_error(-20398,'Demo lost earlier pending work: 28_academic_year_demo.sql/injected_failure');end if;
 dbms_output.put_line('TX_PASS|28_academic_year_demo.sql|injected_failure|earlier_pending_work_kept');
 rollback to transaction_case_start;
 select year_label into l_label from study_years where study_year_no=1;
 if l_label<>:tx_previous_label then raise_application_error(-20398,'Demo committed the caller transaction: 28_academic_year_demo.sql/injected_failure');end if;
 dbms_output.put_line('TX_PASS|28_academic_year_demo.sql|injected_failure|not_committed_and_restored');
exception when others then rollback to transaction_suite_start;raise;
end;
/


prompt TRANSACTION_CASE|29_defense_demo.sql|success
savepoint transaction_case_start;
begin
 select year_label into :tx_previous_label from study_years where study_year_no=1;
 update study_years set year_label='TX_CHECK_28' where study_year_no=1;
end;
/

-- F5 in SQL Developer as UNIVERSITY_PROJECT. Run in a clean transaction.
set define off
set echo on
set long 2000000
set longchunksize 32767
set pagesize 0
set serveroutput on size unlimited
prompt PART_1_ELEVEN_REAL_CREATE_TABLE_DEFINITIONS
select dbms_metadata.get_ddl('TABLE',table_name) from user_tables order by table_name;
prompt PART_2_EXECUTED_INSERT_SELECT_UPDATE_DELETE_FOR_EVERY_TABLE
-- C=INSERT, R=SELECT, U=UPDATE, D=DELETE: one actual operation of each kind
-- for all eleven tables. Protected tables are changed through UNIVERSITY_API.
-- Run with F5 in SQL Developer after installing the current 02_programs.sql.
-- No COMMIT or DDL. Own changes are rolled back; caller's earlier work is kept.
-- Sequences advance normally even when table changes are rolled back.
set define off
set serveroutput on size unlimited
whenever sqlerror continue none

declare
    l_checks pls_integer:=0;
    l_id number; l_year number; l_sem number; l_title number; l_specialty number;
    l_teacher number; l_other number; l_fixture_teacher number; l_discipline number; l_curriculum number; l_temp_specialty number;
    l_courses sys.odcinumberlist;
    l_grades university_api.t_grade_list;
    l_student varchar2(20):='CRUD_'||substr(rawtohex(sys_guid()),1,15);
    l_name varchar2(254); l_n number; l_term number;
    type t_names is table of varchar2(40) index by pls_integer;
    type t_snapshots is table of clob index by pls_integer;
    l_tables t_names; l_order t_names; l_before t_snapshots; l_after clob;
    procedure ok(p_test boolean,p_message varchar2) is
    begin
        if p_test is null or not p_test then raise_application_error(-20801,p_message); end if;
        l_checks:=l_checks+1;
        dbms_output.put_line('PASS: '||p_message);
    end;
    procedure snapshot_before is
    begin
        l_tables(1):='SPECIALTIES'; l_order(1):='specialty_id';
        l_tables(2):='ACADEMIC_TITLES'; l_order(2):='title_id';
        l_tables(3):='STUDY_YEARS'; l_order(3):='study_year_no';
        l_tables(4):='SEMESTERS'; l_order(4):='semester_no';
        l_tables(5):='GRADE_SCALE'; l_order(5):='grade_value';
        l_tables(6):='STUDENTS'; l_order(6):='faculty_number';
        l_tables(7):='TEACHERS'; l_order(7):='teacher_id';
        l_tables(8):='DISCIPLINES'; l_order(8):='discipline_id';
        l_tables(9):='DISCIPLINE_TEACHERS'; l_order(9):='curriculum_id,teacher_id,academic_year';
        l_tables(10):='GRADES'; l_order(10):='faculty_number,curriculum_id';
        l_tables(11):='CURRICULUM'; l_order(11):='curriculum_id';
        for i in 1..11 loop
            l_before(i):=dbms_xmlgen.getxml('select * from '||l_tables(i)||' order by '||l_order(i));
        end loop;
    end;
begin
    if user<>'UNIVERSITY_PROJECT' then raise_application_error(-20000,'Use UNIVERSITY_PROJECT.'); end if;
    savepoint crud_demo_start;
    lock table students,teachers,disciplines,discipline_teachers,grades,
        specialties,academic_titles,study_years,semesters,grade_scale,curriculum in exclusive mode nowait;
    snapshot_before;
    select min(specialty_id) into l_specialty from specialties;
    select min(title_id) into l_title from academic_titles;
    select min(study_year_no) into l_year from study_years;
    select min(semester_no) into l_sem from semesters;
    select min(teacher_id) into l_teacher from teachers;
    select discipline_id bulk collect into l_courses from
        (select discipline_id from disciplines order by discipline_id) where rownum<=3;
    if l_courses.count<3 or l_teacher is null then
        raise_application_error(-20802,'Load the supplied sample data first.');
    end if;

    -- SPECIALTIES: INSERT / SELECT / UPDATE / DELETE.
    insert into specialties(specialty_name) values('CRUD specialty') returning specialty_id into l_id;
    ok(sql%rowcount=1,'SPECIALTIES C');
    select specialty_name into l_name from specialties where specialty_id=l_id;
    ok(l_name='CRUD specialty','SPECIALTIES R');
    update specialties set specialty_name='CRUD specialty updated' where specialty_id=l_id;
    select specialty_name into l_name from specialties where specialty_id=l_id;
    ok(l_name='CRUD specialty updated','SPECIALTIES U');
    delete from specialties where specialty_id=l_id;
    ok(sql%rowcount=1,'SPECIALTIES D');

    -- ACADEMIC_TITLES.
    insert into academic_titles(title_name) values('CRUD title') returning title_id into l_id;
    ok(sql%rowcount=1,'ACADEMIC_TITLES C');
    select title_name into l_name from academic_titles where title_id=l_id;
    ok(l_name='CRUD title','ACADEMIC_TITLES R');
    update academic_titles set title_name='CRUD title updated' where title_id=l_id;
    select title_name into l_name from academic_titles where title_id=l_id;
    ok(l_name='CRUD title updated','ACADEMIC_TITLES U');
    delete from academic_titles where title_id=l_id;
    ok(sql%rowcount=1,'ACADEMIC_TITLES D');

    -- STUDY_YEARS: use a free positive natural key.
    select max(study_year_no)+1 into l_id from study_years;
    insert into study_years values(l_id,'CRUD year');
    ok(sql%rowcount=1,'STUDY_YEARS C');
    select year_label into l_name from study_years where study_year_no=l_id;
    ok(l_name='CRUD year','STUDY_YEARS R');
    update study_years set year_label='CRUD year updated' where study_year_no=l_id;
    select year_label into l_name from study_years where study_year_no=l_id;
    ok(l_name='CRUD year updated','STUDY_YEARS U');
    delete from study_years where study_year_no=l_id;
    ok(sql%rowcount=1,'STUDY_YEARS D');

    -- SEMESTERS: an unused fixture year keeps the year/term formula valid.
    insert into study_years values(l_id,'CRUD semester fixture');
    l_n:=2*(l_id-1)+1;
    insert into semesters values(l_n,l_id,1);
    ok(sql%rowcount=1,'SEMESTERS C');
    select term_no into l_term from semesters where semester_no=l_n;
    ok(l_term=1,'SEMESTERS R');
    update semesters set semester_no=l_n+1,term_no=2 where semester_no=l_n;
    select term_no into l_term from semesters where semester_no=l_n+1;
    ok(l_term=2,'SEMESTERS U');
    delete from semesters where semester_no=l_n+1;
    ok(sql%rowcount=1,'SEMESTERS D');
    delete from study_years where study_year_no=l_id;

    -- GRADE_SCALE already contains all five legal values (2..6).
    -- In a savepoint, move references 6 -> 5, free 6, and demonstrate CRUD.
    -- Restore BOTH the original scale row and grades immediately afterwards.
    savepoint crud_scale_fixture;
    for g in (select g.faculty_number,c.discipline_id,g.grade_date from grades g join curriculum c on c.curriculum_id=g.curriculum_id where g.grade_value=6) loop
        university_api.set_grade(g.faculty_number,g.discipline_id,5,g.grade_date);
    end loop;
    delete from grade_scale where grade_value=6;
    insert into grade_scale values(6,'CRUD excellent',1);
    ok(sql%rowcount=1,'GRADE_SCALE C');
    select grade_label into l_name from grade_scale where grade_value=6;
    ok(l_name='CRUD excellent','GRADE_SCALE R');
    update grade_scale set grade_label='CRUD excellent updated' where grade_value=6;
    select grade_label into l_name from grade_scale where grade_value=6;
    ok(l_name='CRUD excellent updated','GRADE_SCALE U');
    delete from grade_scale where grade_value=6;
    ok(sql%rowcount=1,'GRADE_SCALE D');
    rollback to crud_scale_fixture;

    -- TEACHERS: create a teacher with two existing courses, then remove him.
    university_api.create_teacher_for_disciplines('CRUD',null,'Teacher',l_title,
        '+359000009999','crud.teacher@university.example',
        sys.odcinumberlist(l_courses(1),l_courses(2)),l_id,p_specialty=>1);
    select count(*) into l_n from teachers where teacher_id=l_id;
    ok(l_n=1,'TEACHERS C');
    select first_name into l_name from teachers where teacher_id=l_id;
    ok(l_name='CRUD','TEACHERS R');
    university_api.update_teacher(l_id,'CRUD updated',null,'Teacher',l_title,
        '+359000009998','crud.teacher.updated@university.example');
    select first_name into l_name from teachers where teacher_id=l_id;
    ok(l_name='CRUD updated','TEACHERS U');
    university_api.delete_teacher(l_id);
    select count(*) into l_n from teachers where teacher_id=l_id;
    ok(l_n=0,'TEACHERS D');

    -- DISCIPLINES: no enrolled students; teacher keeps his original courses.
    university_api.add_discipline('CRUD discipline',l_sem,l_teacher,l_discipline,p_specialty=>1);
    select count(*) into l_n from disciplines where discipline_id=l_discipline;
    ok(l_n=1,'DISCIPLINES C');
    select discipline_name into l_name from disciplines where discipline_id=l_discipline;
    ok(l_name='CRUD discipline','DISCIPLINES R');
    university_api.update_discipline(l_discipline,'CRUD discipline updated');
    select discipline_name into l_name from disciplines where discipline_id=l_discipline;
    ok(l_name='CRUD discipline updated','DISCIPLINES U');
    university_api.delete_discipline(l_discipline);
    select count(*) into l_n from disciplines where discipline_id=l_discipline;
    ok(l_n=0,'DISCIPLINES D');

    -- STUDENTS: create together with two mandatory grades.
    l_grades(1).teacher_id:=1;l_grades(2).teacher_id:=1;
    l_grades(1).discipline_id:=l_courses(1); l_grades(1).grade_value:=5;
    l_grades(1).grade_date:=date '2026-10-13';
    l_grades(2).discipline_id:=l_courses(2); l_grades(2).grade_value:=6;
    l_grades(2).grade_date:=date '2026-10-13';
    university_api.create_student(l_student,'CRUD',null,'Student',l_specialty,l_year,
        'crud.student@university.example',l_grades);
    select count(*) into l_n from students where faculty_number=l_student;
    ok(l_n=1,'STUDENTS C');
    select first_name into l_name from students where faculty_number=l_student;
    ok(l_name='CRUD','STUDENTS R');
    university_api.update_student(l_student,'CRUD updated',null,'Student',l_specialty,l_year,
        'crud.student.updated@university.example');
    select first_name into l_name from students where faculty_number=l_student;
    ok(l_name='CRUD updated','STUDENTS U');

    -- GRADES: third grade can be deleted while the student retains two.
    grade_ins(l_student,l_courses(3),4,date '2026-10-13');
    select count(*) into l_n from grades where faculty_number=l_student and curriculum_id=university_api.curriculum_for(l_student,l_courses(3));
    ok(l_n=1,'GRADES C');
    select grade_value into l_n from grades where faculty_number=l_student and curriculum_id=university_api.curriculum_for(l_student,l_courses(3));
    ok(l_n=4,'GRADES R');
    grade_upd(l_student,l_courses(3),5,date '2026-10-14');
    select grade_value into l_n from grades where faculty_number=l_student and curriculum_id=university_api.curriculum_for(l_student,l_courses(3));
    ok(l_n=5,'GRADES U');
    university_api.delete_grade(l_student,l_courses(3));
    select count(*) into l_n from grades where faculty_number=l_student and curriculum_id=university_api.curriculum_for(l_student,l_courses(3));
    ok(l_n=0,'GRADES D');
    university_api.delete_student(l_student);
    select count(*) into l_n from students where faculty_number=l_student;
    ok(l_n=0,'STUDENTS D');

    -- DISCIPLINE_TEACHERS: create an extra assignment, update its teacher,
    -- then delete it. Every course always keeps its original teacher(s).
    university_api.create_teacher_for_disciplines('CRUD',null,'Assignment fixture',l_title,
        '+359000009997','crud.assignment@university.example',
        sys.odcinumberlist(l_courses(1),l_courses(2)),l_fixture_teacher,p_specialty=>1);
    select min(teacher_id) into l_other from teachers t
    where t.teacher_id<>l_fixture_teacher and not exists
        (select 1 from discipline_teachers dt where dt.teacher_id=t.teacher_id and dt.curriculum_id=(select curriculum_id from curriculum where specialty_id=l_specialty and discipline_id=l_courses(3)));
    if l_other is null then raise_application_error(-20802,'No free co-teacher for this demonstration.'); end if;
    university_api.assign_teacher(l_courses(3),l_fixture_teacher,p_specialty=>1);
    select count(*) into l_n from discipline_teachers where curriculum_id=(select curriculum_id from curriculum where specialty_id=l_specialty and discipline_id=l_courses(3)) and teacher_id=l_fixture_teacher;
    ok(l_n=1,'DISCIPLINE_TEACHERS C');
    select teacher_id into l_n from discipline_teachers where curriculum_id=(select curriculum_id from curriculum where specialty_id=l_specialty and discipline_id=l_courses(3)) and teacher_id=l_fixture_teacher;
    ok(l_n=l_fixture_teacher,'DISCIPLINE_TEACHERS R');
    university_api.replace_teacher(l_courses(3),l_fixture_teacher,l_other,p_specialty=>1);
    select count(*) into l_n from discipline_teachers where curriculum_id=(select curriculum_id from curriculum where specialty_id=l_specialty and discipline_id=l_courses(3)) and teacher_id=l_other;
    ok(l_n=1,'DISCIPLINE_TEACHERS U');
    university_api.unassign_teacher(l_courses(3),l_other,p_specialty=>1);
    select count(*) into l_n from discipline_teachers where curriculum_id=(select curriculum_id from curriculum where specialty_id=l_specialty and discipline_id=l_courses(3)) and teacher_id=l_other;
    ok(l_n=0,'DISCIPLINE_TEACHERS D');
    university_api.delete_teacher(l_fixture_teacher);


    -- CURRICULUM: a course may have different semesters in different specialties.
    insert into specialties(specialty_name) values('CRUD curriculum fixture') returning specialty_id into l_temp_specialty;
    university_api.add_curriculum(l_temp_specialty,l_courses(1),1,l_teacher,l_curriculum);
    select count(*) into l_n from curriculum where curriculum_id=l_curriculum;
    ok(l_n=1,'CURRICULUM C');
    select semester_no into l_n from curriculum where curriculum_id=l_curriculum;
    ok(l_n=1,'CURRICULUM R');
    university_api.update_curriculum(l_curriculum,2);
    select semester_no into l_n from curriculum where curriculum_id=l_curriculum;
    ok(l_n=2,'CURRICULUM U');
    university_api.delete_curriculum(l_curriculum);
    select count(*) into l_n from curriculum where curriculum_id=l_curriculum;
    ok(l_n=0,'CURRICULUM D');
    delete from specialties where specialty_id=l_temp_specialty;

    university_api.validate_rules;
    ok(l_checks=44,'44 CRUD operations actually succeeded');
    rollback to crud_demo_start;
    for i in 1..11 loop
        l_after:=dbms_xmlgen.getxml('select * from '||l_tables(i)||' order by '||l_order(i));
        ok(dbms_lob.compare(l_before(i),l_after)=0,l_tables(i)||' all rows and fields restored');
        dbms_lob.freetemporary(l_before(i)); dbms_lob.freetemporary(l_after);
    end loop;
    dbms_output.put_line('CRUD_ALL_TABLES_PASSED: 44 operations; 11 tables; 56 checks; own changes rolled back');
exception when others then
    rollback to crud_demo_start;
    raise;
end;
/

prompt DEFENSE_DEMO_COMPLETED


declare n number;l_label study_years.year_label%type;
begin
 select count(*) into n from study_years where study_year_no=1 and year_label='TX_CHECK_28';
 if n<>1 then raise_application_error(-20398,'Demo lost earlier pending work: 29_defense_demo.sql/success');end if;
 dbms_output.put_line('TX_PASS|29_defense_demo.sql|success|earlier_pending_work_kept');
 rollback to transaction_case_start;
 select year_label into l_label from study_years where study_year_no=1;
 if l_label<>:tx_previous_label then raise_application_error(-20398,'Demo committed the caller transaction: 29_defense_demo.sql/success');end if;
 dbms_output.put_line('TX_PASS|29_defense_demo.sql|success|not_committed_and_restored');
exception when others then rollback to transaction_suite_start;raise;
end;
/


prompt TRANSACTION_CASE|29_defense_demo.sql|injected_failure
savepoint transaction_case_start;
begin
 select year_label into :tx_previous_label from study_years where study_year_no=1;
 update study_years set year_label='TX_CHECK_29' where study_year_no=1;
end;
/

-- F5 in SQL Developer as UNIVERSITY_PROJECT. Run in a clean transaction.
set define off
set echo on
set long 2000000
set longchunksize 32767
set pagesize 0
set serveroutput on size unlimited
prompt PART_1_ELEVEN_REAL_CREATE_TABLE_DEFINITIONS
select dbms_metadata.get_ddl('TABLE',table_name) from user_tables order by table_name;
prompt PART_2_EXECUTED_INSERT_SELECT_UPDATE_DELETE_FOR_EVERY_TABLE
-- C=INSERT, R=SELECT, U=UPDATE, D=DELETE: one actual operation of each kind
-- for all eleven tables. Protected tables are changed through UNIVERSITY_API.
-- Run with F5 in SQL Developer after installing the current 02_programs.sql.
-- No COMMIT or DDL. Own changes are rolled back; caller's earlier work is kept.
-- Sequences advance normally even when table changes are rolled back.
set define off
set serveroutput on size unlimited
whenever sqlerror continue none

declare
    l_checks pls_integer:=0;
    l_id number; l_year number; l_sem number; l_title number; l_specialty number;
    l_teacher number; l_other number; l_fixture_teacher number; l_discipline number; l_curriculum number; l_temp_specialty number;
    l_courses sys.odcinumberlist;
    l_grades university_api.t_grade_list;
    l_student varchar2(20):='CRUD_'||substr(rawtohex(sys_guid()),1,15);
    l_name varchar2(254); l_n number; l_term number;
    type t_names is table of varchar2(40) index by pls_integer;
    type t_snapshots is table of clob index by pls_integer;
    l_tables t_names; l_order t_names; l_before t_snapshots; l_after clob;
    procedure ok(p_test boolean,p_message varchar2) is
    begin
        if p_test is null or not p_test then raise_application_error(-20801,p_message); end if;
        l_checks:=l_checks+1;
        dbms_output.put_line('PASS: '||p_message);
    end;
    procedure snapshot_before is
    begin
        l_tables(1):='SPECIALTIES'; l_order(1):='specialty_id';
        l_tables(2):='ACADEMIC_TITLES'; l_order(2):='title_id';
        l_tables(3):='STUDY_YEARS'; l_order(3):='study_year_no';
        l_tables(4):='SEMESTERS'; l_order(4):='semester_no';
        l_tables(5):='GRADE_SCALE'; l_order(5):='grade_value';
        l_tables(6):='STUDENTS'; l_order(6):='faculty_number';
        l_tables(7):='TEACHERS'; l_order(7):='teacher_id';
        l_tables(8):='DISCIPLINES'; l_order(8):='discipline_id';
        l_tables(9):='DISCIPLINE_TEACHERS'; l_order(9):='curriculum_id,teacher_id,academic_year';
        l_tables(10):='GRADES'; l_order(10):='faculty_number,curriculum_id';
        l_tables(11):='CURRICULUM'; l_order(11):='curriculum_id';
        for i in 1..11 loop
            l_before(i):=dbms_xmlgen.getxml('select * from '||l_tables(i)||' order by '||l_order(i));
        end loop;
    end;
begin
    if user<>'UNIVERSITY_PROJECT' then raise_application_error(-20000,'Use UNIVERSITY_PROJECT.'); end if;
    savepoint crud_demo_start;
 raise_application_error(-20399,'Injected demo failure');

    lock table students,teachers,disciplines,discipline_teachers,grades,
        specialties,academic_titles,study_years,semesters,grade_scale,curriculum in exclusive mode nowait;
    snapshot_before;
    select min(specialty_id) into l_specialty from specialties;
    select min(title_id) into l_title from academic_titles;
    select min(study_year_no) into l_year from study_years;
    select min(semester_no) into l_sem from semesters;
    select min(teacher_id) into l_teacher from teachers;
    select discipline_id bulk collect into l_courses from
        (select discipline_id from disciplines order by discipline_id) where rownum<=3;
    if l_courses.count<3 or l_teacher is null then
        raise_application_error(-20802,'Load the supplied sample data first.');
    end if;

    -- SPECIALTIES: INSERT / SELECT / UPDATE / DELETE.
    insert into specialties(specialty_name) values('CRUD specialty') returning specialty_id into l_id;
    ok(sql%rowcount=1,'SPECIALTIES C');
    select specialty_name into l_name from specialties where specialty_id=l_id;
    ok(l_name='CRUD specialty','SPECIALTIES R');
    update specialties set specialty_name='CRUD specialty updated' where specialty_id=l_id;
    select specialty_name into l_name from specialties where specialty_id=l_id;
    ok(l_name='CRUD specialty updated','SPECIALTIES U');
    delete from specialties where specialty_id=l_id;
    ok(sql%rowcount=1,'SPECIALTIES D');

    -- ACADEMIC_TITLES.
    insert into academic_titles(title_name) values('CRUD title') returning title_id into l_id;
    ok(sql%rowcount=1,'ACADEMIC_TITLES C');
    select title_name into l_name from academic_titles where title_id=l_id;
    ok(l_name='CRUD title','ACADEMIC_TITLES R');
    update academic_titles set title_name='CRUD title updated' where title_id=l_id;
    select title_name into l_name from academic_titles where title_id=l_id;
    ok(l_name='CRUD title updated','ACADEMIC_TITLES U');
    delete from academic_titles where title_id=l_id;
    ok(sql%rowcount=1,'ACADEMIC_TITLES D');

    -- STUDY_YEARS: use a free positive natural key.
    select max(study_year_no)+1 into l_id from study_years;
    insert into study_years values(l_id,'CRUD year');
    ok(sql%rowcount=1,'STUDY_YEARS C');
    select year_label into l_name from study_years where study_year_no=l_id;
    ok(l_name='CRUD year','STUDY_YEARS R');
    update study_years set year_label='CRUD year updated' where study_year_no=l_id;
    select year_label into l_name from study_years where study_year_no=l_id;
    ok(l_name='CRUD year updated','STUDY_YEARS U');
    delete from study_years where study_year_no=l_id;
    ok(sql%rowcount=1,'STUDY_YEARS D');

    -- SEMESTERS: an unused fixture year keeps the year/term formula valid.
    insert into study_years values(l_id,'CRUD semester fixture');
    l_n:=2*(l_id-1)+1;
    insert into semesters values(l_n,l_id,1);
    ok(sql%rowcount=1,'SEMESTERS C');
    select term_no into l_term from semesters where semester_no=l_n;
    ok(l_term=1,'SEMESTERS R');
    update semesters set semester_no=l_n+1,term_no=2 where semester_no=l_n;
    select term_no into l_term from semesters where semester_no=l_n+1;
    ok(l_term=2,'SEMESTERS U');
    delete from semesters where semester_no=l_n+1;
    ok(sql%rowcount=1,'SEMESTERS D');
    delete from study_years where study_year_no=l_id;

    -- GRADE_SCALE already contains all five legal values (2..6).
    -- In a savepoint, move references 6 -> 5, free 6, and demonstrate CRUD.
    -- Restore BOTH the original scale row and grades immediately afterwards.
    savepoint crud_scale_fixture;
    for g in (select g.faculty_number,c.discipline_id,g.grade_date from grades g join curriculum c on c.curriculum_id=g.curriculum_id where g.grade_value=6) loop
        university_api.set_grade(g.faculty_number,g.discipline_id,5,g.grade_date);
    end loop;
    delete from grade_scale where grade_value=6;
    insert into grade_scale values(6,'CRUD excellent',1);
    ok(sql%rowcount=1,'GRADE_SCALE C');
    select grade_label into l_name from grade_scale where grade_value=6;
    ok(l_name='CRUD excellent','GRADE_SCALE R');
    update grade_scale set grade_label='CRUD excellent updated' where grade_value=6;
    select grade_label into l_name from grade_scale where grade_value=6;
    ok(l_name='CRUD excellent updated','GRADE_SCALE U');
    delete from grade_scale where grade_value=6;
    ok(sql%rowcount=1,'GRADE_SCALE D');
    rollback to crud_scale_fixture;

    -- TEACHERS: create a teacher with two existing courses, then remove him.
    university_api.create_teacher_for_disciplines('CRUD',null,'Teacher',l_title,
        '+359000009999','crud.teacher@university.example',
        sys.odcinumberlist(l_courses(1),l_courses(2)),l_id,p_specialty=>1);
    select count(*) into l_n from teachers where teacher_id=l_id;
    ok(l_n=1,'TEACHERS C');
    select first_name into l_name from teachers where teacher_id=l_id;
    ok(l_name='CRUD','TEACHERS R');
    university_api.update_teacher(l_id,'CRUD updated',null,'Teacher',l_title,
        '+359000009998','crud.teacher.updated@university.example');
    select first_name into l_name from teachers where teacher_id=l_id;
    ok(l_name='CRUD updated','TEACHERS U');
    university_api.delete_teacher(l_id);
    select count(*) into l_n from teachers where teacher_id=l_id;
    ok(l_n=0,'TEACHERS D');

    -- DISCIPLINES: no enrolled students; teacher keeps his original courses.
    university_api.add_discipline('CRUD discipline',l_sem,l_teacher,l_discipline,p_specialty=>1);
    select count(*) into l_n from disciplines where discipline_id=l_discipline;
    ok(l_n=1,'DISCIPLINES C');
    select discipline_name into l_name from disciplines where discipline_id=l_discipline;
    ok(l_name='CRUD discipline','DISCIPLINES R');
    university_api.update_discipline(l_discipline,'CRUD discipline updated');
    select discipline_name into l_name from disciplines where discipline_id=l_discipline;
    ok(l_name='CRUD discipline updated','DISCIPLINES U');
    university_api.delete_discipline(l_discipline);
    select count(*) into l_n from disciplines where discipline_id=l_discipline;
    ok(l_n=0,'DISCIPLINES D');

    -- STUDENTS: create together with two mandatory grades.
    l_grades(1).teacher_id:=1;l_grades(2).teacher_id:=1;
    l_grades(1).discipline_id:=l_courses(1); l_grades(1).grade_value:=5;
    l_grades(1).grade_date:=date '2026-10-13';
    l_grades(2).discipline_id:=l_courses(2); l_grades(2).grade_value:=6;
    l_grades(2).grade_date:=date '2026-10-13';
    university_api.create_student(l_student,'CRUD',null,'Student',l_specialty,l_year,
        'crud.student@university.example',l_grades);
    select count(*) into l_n from students where faculty_number=l_student;
    ok(l_n=1,'STUDENTS C');
    select first_name into l_name from students where faculty_number=l_student;
    ok(l_name='CRUD','STUDENTS R');
    university_api.update_student(l_student,'CRUD updated',null,'Student',l_specialty,l_year,
        'crud.student.updated@university.example');
    select first_name into l_name from students where faculty_number=l_student;
    ok(l_name='CRUD updated','STUDENTS U');

    -- GRADES: third grade can be deleted while the student retains two.
    grade_ins(l_student,l_courses(3),4,date '2026-10-13');
    select count(*) into l_n from grades where faculty_number=l_student and curriculum_id=university_api.curriculum_for(l_student,l_courses(3));
    ok(l_n=1,'GRADES C');
    select grade_value into l_n from grades where faculty_number=l_student and curriculum_id=university_api.curriculum_for(l_student,l_courses(3));
    ok(l_n=4,'GRADES R');
    grade_upd(l_student,l_courses(3),5,date '2026-10-14');
    select grade_value into l_n from grades where faculty_number=l_student and curriculum_id=university_api.curriculum_for(l_student,l_courses(3));
    ok(l_n=5,'GRADES U');
    university_api.delete_grade(l_student,l_courses(3));
    select count(*) into l_n from grades where faculty_number=l_student and curriculum_id=university_api.curriculum_for(l_student,l_courses(3));
    ok(l_n=0,'GRADES D');
    university_api.delete_student(l_student);
    select count(*) into l_n from students where faculty_number=l_student;
    ok(l_n=0,'STUDENTS D');

    -- DISCIPLINE_TEACHERS: create an extra assignment, update its teacher,
    -- then delete it. Every course always keeps its original teacher(s).
    university_api.create_teacher_for_disciplines('CRUD',null,'Assignment fixture',l_title,
        '+359000009997','crud.assignment@university.example',
        sys.odcinumberlist(l_courses(1),l_courses(2)),l_fixture_teacher,p_specialty=>1);
    select min(teacher_id) into l_other from teachers t
    where t.teacher_id<>l_fixture_teacher and not exists
        (select 1 from discipline_teachers dt where dt.teacher_id=t.teacher_id and dt.curriculum_id=(select curriculum_id from curriculum where specialty_id=l_specialty and discipline_id=l_courses(3)));
    if l_other is null then raise_application_error(-20802,'No free co-teacher for this demonstration.'); end if;
    university_api.assign_teacher(l_courses(3),l_fixture_teacher,p_specialty=>1);
    select count(*) into l_n from discipline_teachers where curriculum_id=(select curriculum_id from curriculum where specialty_id=l_specialty and discipline_id=l_courses(3)) and teacher_id=l_fixture_teacher;
    ok(l_n=1,'DISCIPLINE_TEACHERS C');
    select teacher_id into l_n from discipline_teachers where curriculum_id=(select curriculum_id from curriculum where specialty_id=l_specialty and discipline_id=l_courses(3)) and teacher_id=l_fixture_teacher;
    ok(l_n=l_fixture_teacher,'DISCIPLINE_TEACHERS R');
    university_api.replace_teacher(l_courses(3),l_fixture_teacher,l_other,p_specialty=>1);
    select count(*) into l_n from discipline_teachers where curriculum_id=(select curriculum_id from curriculum where specialty_id=l_specialty and discipline_id=l_courses(3)) and teacher_id=l_other;
    ok(l_n=1,'DISCIPLINE_TEACHERS U');
    university_api.unassign_teacher(l_courses(3),l_other,p_specialty=>1);
    select count(*) into l_n from discipline_teachers where curriculum_id=(select curriculum_id from curriculum where specialty_id=l_specialty and discipline_id=l_courses(3)) and teacher_id=l_other;
    ok(l_n=0,'DISCIPLINE_TEACHERS D');
    university_api.delete_teacher(l_fixture_teacher);


    -- CURRICULUM: a course may have different semesters in different specialties.
    insert into specialties(specialty_name) values('CRUD curriculum fixture') returning specialty_id into l_temp_specialty;
    university_api.add_curriculum(l_temp_specialty,l_courses(1),1,l_teacher,l_curriculum);
    select count(*) into l_n from curriculum where curriculum_id=l_curriculum;
    ok(l_n=1,'CURRICULUM C');
    select semester_no into l_n from curriculum where curriculum_id=l_curriculum;
    ok(l_n=1,'CURRICULUM R');
    university_api.update_curriculum(l_curriculum,2);
    select semester_no into l_n from curriculum where curriculum_id=l_curriculum;
    ok(l_n=2,'CURRICULUM U');
    university_api.delete_curriculum(l_curriculum);
    select count(*) into l_n from curriculum where curriculum_id=l_curriculum;
    ok(l_n=0,'CURRICULUM D');
    delete from specialties where specialty_id=l_temp_specialty;

    university_api.validate_rules;
    ok(l_checks=44,'44 CRUD operations actually succeeded');
    rollback to crud_demo_start;
    for i in 1..11 loop
        l_after:=dbms_xmlgen.getxml('select * from '||l_tables(i)||' order by '||l_order(i));
        ok(dbms_lob.compare(l_before(i),l_after)=0,l_tables(i)||' all rows and fields restored');
        dbms_lob.freetemporary(l_before(i)); dbms_lob.freetemporary(l_after);
    end loop;
    dbms_output.put_line('CRUD_ALL_TABLES_PASSED: 44 operations; 11 tables; 56 checks; own changes rolled back');
exception when others then
    rollback to crud_demo_start;
    raise;
end;
/

prompt DEFENSE_DEMO_COMPLETED


declare n number;l_label study_years.year_label%type;
begin
 select count(*) into n from study_years where study_year_no=1 and year_label='TX_CHECK_29';
 if n<>1 then raise_application_error(-20398,'Demo lost earlier pending work: 29_defense_demo.sql/injected_failure');end if;
 dbms_output.put_line('TX_PASS|29_defense_demo.sql|injected_failure|earlier_pending_work_kept');
 rollback to transaction_case_start;
 select year_label into l_label from study_years where study_year_no=1;
 if l_label<>:tx_previous_label then raise_application_error(-20398,'Demo committed the caller transaction: 29_defense_demo.sql/injected_failure');end if;
 dbms_output.put_line('TX_PASS|29_defense_demo.sql|injected_failure|not_committed_and_restored');
exception when others then rollback to transaction_suite_start;raise;
end;
/


prompt TRANSACTION_CASE|30_teacher_select_rules_demo.sql|success
savepoint transaction_case_start;
begin
 select year_label into :tx_previous_label from study_years where study_year_no=1;
 update study_years set year_label='TX_CHECK_30' where study_year_no=1;
end;
/

-- Read-only classroom demonstration. F5 as UNIVERSITY_PROJECT.
set define off
set serveroutput on size unlimited
set linesize 420
whenever sqlerror continue none

prompt KEYWORD_IN_RELATED_OBJECT_TITLE
-- Professor is a title, just as Manager is a position on the board.
exec university_api.find_teachers_by_title(unistr('\043f\0440\043e\0444\0435\0441\043e\0440'));

prompt KEYWORD_IN_RELATED_OBJECT_SPECIALTY
exec university_api.find_students_by_specialty(unistr('\043a\043e\043c\043f'));

prompt KEYWORD_IN_STUDENT_NAME
exec find_student(unistr('\0410\043b\0435\043a\0441\0430\043d\0434\044a\0440'));

prompt KEYWORD_IN_DISCIPLINE_NAME_WITH_ALL_TEACHING_CONTEXTS
exec find_discipline(unistr('\0431\0430\0437\0438'));

prompt EXPLICIT_OPEN_FETCH_CLOSE_CURSOR
exec academic_report('00010001');

prompt DECLARED_CURSOR_FOR_LOOP
exec university_api.print_academic_report('00010001');

prompt TEACHER_SELECT_RULES_DEMO_COMPLETED


declare n number;l_label study_years.year_label%type;
begin
 select count(*) into n from study_years where study_year_no=1 and year_label='TX_CHECK_30';
 if n<>1 then raise_application_error(-20398,'Demo lost earlier pending work: 30_teacher_select_rules_demo.sql/success');end if;
 dbms_output.put_line('TX_PASS|30_teacher_select_rules_demo.sql|success|earlier_pending_work_kept');
 rollback to transaction_case_start;
 select year_label into l_label from study_years where study_year_no=1;
 if l_label<>:tx_previous_label then raise_application_error(-20398,'Demo committed the caller transaction: 30_teacher_select_rules_demo.sql/success');end if;
 dbms_output.put_line('TX_PASS|30_teacher_select_rules_demo.sql|success|not_committed_and_restored');
exception when others then rollback to transaction_suite_start;raise;
end;
/


prompt TRANSACTION_CASE|31_teacher_select_rules_validation.sql|success
savepoint transaction_case_start;
begin
 select year_label into :tx_previous_label from study_years where study_year_no=1;
 update study_years set year_label='TX_CHECK_31' where study_year_no=1;
end;
/

-- Reporting fixtures are rolled back. Core minimum-two rules remain active.
set define off
set serveroutput on size unlimited
whenever sqlerror continue none
declare
 n number;checks pls_integer:=0;report clob;title_id number;specialty_id number;
 teacher_a number;teacher_b number;owner_teacher number;curr_a number;curr_b number;
 course_a number;course_b number;course_name varchar2(100);year_label varchar2(30);
 inputs university_api.t_grade_list;
 output_lines dbms_output.chararr;line_count integer;output_text varchar2(32767);
 type t_texts is table of clob index by pls_integer;
 type t_names is table of varchar2(100) index by pls_integer;
 before_rows t_texts;table_names t_names;row_order t_names;
 procedure ok(b boolean,message varchar2) is
 begin
  if b is null or not b then raise_application_error(-20980,message);end if;
  checks:=checks+1;report:=report||'PASS: '||message||chr(10);
 end;
 procedure drain is
 begin
  line_count:=1000;output_text:=null;dbms_output.get_lines(output_lines,line_count);
  for i in 1..line_count loop output_text:=output_text||output_lines(i)||chr(10);end loop;
 end;
 procedure rejected(p_sql varchar2,message varchar2) is actual number:=0;
 begin
  begin execute immediate p_sql;exception when others then actual:=sqlcode;end;
  ok(actual=-20063,message);
 end;
 procedure print_report is offset_no number:=1;piece varchar2(8000);
 begin
  while offset_no<=dbms_lob.getlength(report) loop
   piece:=dbms_lob.substr(report,8000,offset_no);dbms_output.put_line(piece);offset_no:=offset_no+length(piece);
  end loop;
 end;
begin
 if user<>'UNIVERSITY_PROJECT' then raise_application_error(-20000,'Use UNIVERSITY_PROJECT.');end if;
 savepoint teacher_select_validation;
 table_names(1):='SPECIALTIES';row_order(1):='specialty_id';
 table_names(2):='ACADEMIC_TITLES';row_order(2):='title_id';
 table_names(3):='STUDY_YEARS';row_order(3):='study_year_no';
 table_names(4):='SEMESTERS';row_order(4):='semester_no';
 table_names(5):='GRADE_SCALE';row_order(5):='grade_value';
 table_names(6):='STUDENTS';row_order(6):='faculty_number';
 table_names(7):='TEACHERS';row_order(7):='teacher_id';
 table_names(8):='DISCIPLINES';row_order(8):='discipline_id';
 table_names(9):='CURRICULUM';row_order(9):='curriculum_id';
 table_names(10):='DISCIPLINE_TEACHERS';row_order(10):='curriculum_id,teacher_id,academic_year';
 table_names(11):='GRADES';row_order(11):='faculty_number,curriculum_id';
 for i in 1..11 loop before_rows(i):=dbms_xmlgen.getxml('select * from '||table_names(i)||' order by '||row_order(i));end loop;

 select count(*) into n from user_procedures where object_name='UNIVERSITY_API'
 and procedure_name in('FIND_TEACHERS_BY_TITLE','FIND_STUDENTS_BY_SPECIALTY');ok(n=2,'Both related-object keyword procedures are installed');
 select count(*) into n from user_tab_columns where table_name='V_STUDENT_AVERAGES' and column_name='STUDENT_EMAIL';ok(n=1,'Student reporting includes email');
 select count(*) into n from user_tab_columns where table_name='V_TEACHER_RANKING' and column_name in('TEACHER_PHONE','TEACHER_EMAIL');ok(n=2,'Teacher reporting includes both contact fields');
 select count(*) into n from user_tab_columns where table_name='V_ACADEMIC_REPORT' and column_name in('GRADING_TEACHER_TITLE','GRADING_TEACHER_PHONE','GRADING_TEACHER_EMAIL');ok(n=3,'Academic reporting identifies the actual grader with title and contacts');

 select min(teacher_id) into owner_teacher from teachers;
 select min(discipline_id) into course_a from disciplines;
 select min(discipline_id) into course_b from disciplines where discipline_id>course_a;
 select discipline_name into course_name from disciplines where discipline_id=course_a;
 select sy.year_label into year_label from study_years sy where study_year_no=1;
 insert into academic_titles(title_name) values('BOARD Title 100%_\') returning academic_titles.title_id into title_id;
 university_api.create_teacher_for_disciplines('BOARD',null,'Duplicate',title_id,'+359000008801',
  'board.teacher.a@university.example',sys.odcinumberlist(course_a,course_b),teacher_a,2025,p_specialty=>1);
 university_api.create_teacher_for_disciplines('BOARD',null,'Duplicate',title_id,'+359000008802',
  'board.teacher.b@university.example',sys.odcinumberlist(course_a,course_b),teacher_b,2025,p_specialty=>1);
 select count(*) into n from v_teacher_ranking where teacher_id in(teacher_a,teacher_b) and discipline_count=2;
 ok(n=2,'Teachers with the same name retain two independent aggregate rows');

 insert into specialties(specialty_name) values('BOARD specialty 100%_\') returning specialties.specialty_id into specialty_id;
 university_api.add_curriculum(specialty_id,course_a,1,owner_teacher,curr_a,2025);
 university_api.add_curriculum(specialty_id,course_b,2,owner_teacher,curr_b,2025);
 inputs(1).discipline_id:=course_a;inputs(1).grade_value:=4;inputs(1).grade_date:=date '2026-06-15';inputs(1).academic_year:=2025;
 inputs(2).discipline_id:=course_b;inputs(2).grade_value:=4;inputs(2).grade_date:=date '2026-06-15';inputs(2).academic_year:=2025;
 university_api.create_student('BOARD-ONE','BOARD',null,'Duplicate',specialty_id,1,'board.student.a@university.example',inputs);
 inputs(1).grade_value:=6;inputs(2).grade_value:=6;
 university_api.create_student('BOARD-TWO','BOARD',null,'Duplicate',specialty_id,1,'board.student.b@university.example',inputs);
 select count(*) into n from v_student_averages where (faculty_number='BOARD-ONE' and average_grade=4) or(faculty_number='BOARD-TWO' and average_grade=6);
 ok(n=2,'Students with the same name retain their separate averages');

 drain;university_api.find_teachers_by_title('BOARD Title');drain;
 ok(instr(output_text,'Teacher matches: 2')>0,'Title keyword filters the joined reference object');
 ok(instr(output_text,'+359000008801')>0 and instr(output_text,'board.teacher.a@university.example')>0 and instr(output_text,'disciplines: 2')>0,'Title cursor prints full teacher characteristics');
 university_api.find_teachers_by_title('board title');drain;ok(instr(output_text,'Teacher matches: 2')>0,'Title keyword search ignores letter case');
 university_api.find_teachers_by_title('%');drain;ok(instr(output_text,'Teacher matches: 2')>0,'Percent in teacher keyword is literal text');
 university_api.find_teachers_by_title('_');drain;ok(instr(output_text,'Teacher matches: 2')>0,'Underscore in teacher keyword is literal text');
 university_api.find_teachers_by_title('\');drain;ok(instr(output_text,'Teacher matches: 2')>0,'Backslash in teacher keyword is literal text');
 university_api.find_teachers_by_title('BOARD missing title');drain;ok(instr(output_text,'Teacher matches: 0')>0,'No teacher matches is a valid empty result');
 select count(*) into n from teachers;
 university_api.find_teachers_by_title(null);drain;ok(instr(output_text,'Teacher matches: '||n)>0,'Empty title keyword lists all teachers');
 rejected('begin university_api.find_teachers_by_title(rpad(''x'',1001,''x''));end;','Oversized teacher keyword rejected');
 rejected('begin university_api.find_students_by_specialty(rpad(''x'',1001,''x''));end;','Oversized specialty keyword rejected');
 university_api.find_students_by_specialty('board specialty');drain;
 ok(instr(output_text,'Student matches: 2')>0,'Specialty keyword filters the joined reference object');
 ok(instr(output_text,'BOARD-ONE')>0 and instr(output_text,'board.student.a@university.example')>0 and instr(output_text,year_label)>0,'Specialty cursor prints faculty number email specialty and study year');
 university_api.find_students_by_specialty('%');drain;ok(instr(output_text,'Student matches: 2')>0,'Percent in specialty keyword is literal text');
 university_api.find_students_by_specialty('_');drain;ok(instr(output_text,'Student matches: 2')>0,'Underscore in specialty keyword is literal text');
 university_api.find_students_by_specialty('\');drain;ok(instr(output_text,'Student matches: 2')>0,'Backslash in specialty keyword is literal text');
 find_student('BOARD Duplicate');drain;ok(instr(output_text,'Student matches: 2')>0 and instr(output_text,'board.student.b@university.example')>0,'Existing student cursor now includes contact data');
 find_discipline(course_name);drain;ok(instr(output_text,'BOARD specialty 100%_\')>0 and instr(output_text,'teacher1@university.example')>0 and instr(output_text,'2025/2026')>0,'Discipline cursor prints specialty semester teacher contacts and academic year');
 academic_report('BOARD-ONE');drain;ok(instr(output_text,'board.student.a@university.example')>0 and instr(output_text,'teacher1@university.example')>0 and instr(output_text,'2025/2026')>0,'Explicit cursor includes student and grader characteristics');
 university_api.print_academic_report('BOARD-ONE');drain;ok(instr(output_text,'board.student.a@university.example')>0 and instr(output_text,'teacher1@university.example')>0 and instr(output_text,'2025/2026')>0,'FOR cursor includes student and grader characteristics');
 university_api.assign_teacher_year(teacher_a,2026,sys.odcinumberlist(curr_a,curr_b));
 select discipline_count into n from v_teacher_ranking where teacher_id=teacher_a;ok(n=2,'Another year of the same catalogue course does not inflate teacher count');
 select count(*) into n from v_academic_report where faculty_number in('BOARD-ONE','BOARD-TWO');ok(n=4,'Extra assignment year never duplicates academic grades');
 university_api.validate_rules;ok(not university_api.write_allowed,'Business rules pass and write guard is closed');
 rollback to teacher_select_validation;
 for i in 1..11 loop
  ok(dbms_lob.compare(before_rows(i),dbms_xmlgen.getxml('select * from '||table_names(i)||' order by '||row_order(i)))=0,table_names(i)||' all rows and fields restored');
 end loop;
 drain;print_report;
 dbms_output.put_line('TEACHER_SELECT_RULES_VALIDATION_PASSED: '||checks||' checks');
exception when others then rollback to teacher_select_validation;raise;
end;
/


declare n number;l_label study_years.year_label%type;
begin
 select count(*) into n from study_years where study_year_no=1 and year_label='TX_CHECK_31';
 if n<>1 then raise_application_error(-20398,'Demo lost earlier pending work: 31_teacher_select_rules_validation.sql/success');end if;
 dbms_output.put_line('TX_PASS|31_teacher_select_rules_validation.sql|success|earlier_pending_work_kept');
 rollback to transaction_case_start;
 select year_label into l_label from study_years where study_year_no=1;
 if l_label<>:tx_previous_label then raise_application_error(-20398,'Demo committed the caller transaction: 31_teacher_select_rules_validation.sql/success');end if;
 dbms_output.put_line('TX_PASS|31_teacher_select_rules_validation.sql|success|not_committed_and_restored');
exception when others then rollback to transaction_suite_start;raise;
end;
/


prompt TRANSACTION_CASE|31_teacher_select_rules_validation.sql|injected_failure
savepoint transaction_case_start;
begin
 select year_label into :tx_previous_label from study_years where study_year_no=1;
 update study_years set year_label='TX_CHECK_32' where study_year_no=1;
end;
/

-- Reporting fixtures are rolled back. Core minimum-two rules remain active.
set define off
set serveroutput on size unlimited
whenever sqlerror continue none
declare
 n number;checks pls_integer:=0;report clob;title_id number;specialty_id number;
 teacher_a number;teacher_b number;owner_teacher number;curr_a number;curr_b number;
 course_a number;course_b number;course_name varchar2(100);year_label varchar2(30);
 inputs university_api.t_grade_list;
 output_lines dbms_output.chararr;line_count integer;output_text varchar2(32767);
 type t_texts is table of clob index by pls_integer;
 type t_names is table of varchar2(100) index by pls_integer;
 before_rows t_texts;table_names t_names;row_order t_names;
 procedure ok(b boolean,message varchar2) is
 begin
  if b is null or not b then raise_application_error(-20980,message);end if;
  checks:=checks+1;report:=report||'PASS: '||message||chr(10);
 end;
 procedure drain is
 begin
  line_count:=1000;output_text:=null;dbms_output.get_lines(output_lines,line_count);
  for i in 1..line_count loop output_text:=output_text||output_lines(i)||chr(10);end loop;
 end;
 procedure rejected(p_sql varchar2,message varchar2) is actual number:=0;
 begin
  begin execute immediate p_sql;exception when others then actual:=sqlcode;end;
  ok(actual=-20063,message);
 end;
 procedure print_report is offset_no number:=1;piece varchar2(8000);
 begin
  while offset_no<=dbms_lob.getlength(report) loop
   piece:=dbms_lob.substr(report,8000,offset_no);dbms_output.put_line(piece);offset_no:=offset_no+length(piece);
  end loop;
 end;
begin
 if user<>'UNIVERSITY_PROJECT' then raise_application_error(-20000,'Use UNIVERSITY_PROJECT.');end if;
 savepoint teacher_select_validation;
 raise_application_error(-20399,'Injected demo failure');

 table_names(1):='SPECIALTIES';row_order(1):='specialty_id';
 table_names(2):='ACADEMIC_TITLES';row_order(2):='title_id';
 table_names(3):='STUDY_YEARS';row_order(3):='study_year_no';
 table_names(4):='SEMESTERS';row_order(4):='semester_no';
 table_names(5):='GRADE_SCALE';row_order(5):='grade_value';
 table_names(6):='STUDENTS';row_order(6):='faculty_number';
 table_names(7):='TEACHERS';row_order(7):='teacher_id';
 table_names(8):='DISCIPLINES';row_order(8):='discipline_id';
 table_names(9):='CURRICULUM';row_order(9):='curriculum_id';
 table_names(10):='DISCIPLINE_TEACHERS';row_order(10):='curriculum_id,teacher_id,academic_year';
 table_names(11):='GRADES';row_order(11):='faculty_number,curriculum_id';
 for i in 1..11 loop before_rows(i):=dbms_xmlgen.getxml('select * from '||table_names(i)||' order by '||row_order(i));end loop;

 select count(*) into n from user_procedures where object_name='UNIVERSITY_API'
 and procedure_name in('FIND_TEACHERS_BY_TITLE','FIND_STUDENTS_BY_SPECIALTY');ok(n=2,'Both related-object keyword procedures are installed');
 select count(*) into n from user_tab_columns where table_name='V_STUDENT_AVERAGES' and column_name='STUDENT_EMAIL';ok(n=1,'Student reporting includes email');
 select count(*) into n from user_tab_columns where table_name='V_TEACHER_RANKING' and column_name in('TEACHER_PHONE','TEACHER_EMAIL');ok(n=2,'Teacher reporting includes both contact fields');
 select count(*) into n from user_tab_columns where table_name='V_ACADEMIC_REPORT' and column_name in('GRADING_TEACHER_TITLE','GRADING_TEACHER_PHONE','GRADING_TEACHER_EMAIL');ok(n=3,'Academic reporting identifies the actual grader with title and contacts');

 select min(teacher_id) into owner_teacher from teachers;
 select min(discipline_id) into course_a from disciplines;
 select min(discipline_id) into course_b from disciplines where discipline_id>course_a;
 select discipline_name into course_name from disciplines where discipline_id=course_a;
 select sy.year_label into year_label from study_years sy where study_year_no=1;
 insert into academic_titles(title_name) values('BOARD Title 100%_\') returning academic_titles.title_id into title_id;
 university_api.create_teacher_for_disciplines('BOARD',null,'Duplicate',title_id,'+359000008801',
  'board.teacher.a@university.example',sys.odcinumberlist(course_a,course_b),teacher_a,2025,p_specialty=>1);
 university_api.create_teacher_for_disciplines('BOARD',null,'Duplicate',title_id,'+359000008802',
  'board.teacher.b@university.example',sys.odcinumberlist(course_a,course_b),teacher_b,2025,p_specialty=>1);
 select count(*) into n from v_teacher_ranking where teacher_id in(teacher_a,teacher_b) and discipline_count=2;
 ok(n=2,'Teachers with the same name retain two independent aggregate rows');

 insert into specialties(specialty_name) values('BOARD specialty 100%_\') returning specialties.specialty_id into specialty_id;
 university_api.add_curriculum(specialty_id,course_a,1,owner_teacher,curr_a,2025);
 university_api.add_curriculum(specialty_id,course_b,2,owner_teacher,curr_b,2025);
 inputs(1).discipline_id:=course_a;inputs(1).grade_value:=4;inputs(1).grade_date:=date '2026-06-15';inputs(1).academic_year:=2025;
 inputs(2).discipline_id:=course_b;inputs(2).grade_value:=4;inputs(2).grade_date:=date '2026-06-15';inputs(2).academic_year:=2025;
 university_api.create_student('BOARD-ONE','BOARD',null,'Duplicate',specialty_id,1,'board.student.a@university.example',inputs);
 inputs(1).grade_value:=6;inputs(2).grade_value:=6;
 university_api.create_student('BOARD-TWO','BOARD',null,'Duplicate',specialty_id,1,'board.student.b@university.example',inputs);
 select count(*) into n from v_student_averages where (faculty_number='BOARD-ONE' and average_grade=4) or(faculty_number='BOARD-TWO' and average_grade=6);
 ok(n=2,'Students with the same name retain their separate averages');

 drain;university_api.find_teachers_by_title('BOARD Title');drain;
 ok(instr(output_text,'Teacher matches: 2')>0,'Title keyword filters the joined reference object');
 ok(instr(output_text,'+359000008801')>0 and instr(output_text,'board.teacher.a@university.example')>0 and instr(output_text,'disciplines: 2')>0,'Title cursor prints full teacher characteristics');
 university_api.find_teachers_by_title('board title');drain;ok(instr(output_text,'Teacher matches: 2')>0,'Title keyword search ignores letter case');
 university_api.find_teachers_by_title('%');drain;ok(instr(output_text,'Teacher matches: 2')>0,'Percent in teacher keyword is literal text');
 university_api.find_teachers_by_title('_');drain;ok(instr(output_text,'Teacher matches: 2')>0,'Underscore in teacher keyword is literal text');
 university_api.find_teachers_by_title('\');drain;ok(instr(output_text,'Teacher matches: 2')>0,'Backslash in teacher keyword is literal text');
 university_api.find_teachers_by_title('BOARD missing title');drain;ok(instr(output_text,'Teacher matches: 0')>0,'No teacher matches is a valid empty result');
 select count(*) into n from teachers;
 university_api.find_teachers_by_title(null);drain;ok(instr(output_text,'Teacher matches: '||n)>0,'Empty title keyword lists all teachers');
 rejected('begin university_api.find_teachers_by_title(rpad(''x'',1001,''x''));end;','Oversized teacher keyword rejected');
 rejected('begin university_api.find_students_by_specialty(rpad(''x'',1001,''x''));end;','Oversized specialty keyword rejected');
 university_api.find_students_by_specialty('board specialty');drain;
 ok(instr(output_text,'Student matches: 2')>0,'Specialty keyword filters the joined reference object');
 ok(instr(output_text,'BOARD-ONE')>0 and instr(output_text,'board.student.a@university.example')>0 and instr(output_text,year_label)>0,'Specialty cursor prints faculty number email specialty and study year');
 university_api.find_students_by_specialty('%');drain;ok(instr(output_text,'Student matches: 2')>0,'Percent in specialty keyword is literal text');
 university_api.find_students_by_specialty('_');drain;ok(instr(output_text,'Student matches: 2')>0,'Underscore in specialty keyword is literal text');
 university_api.find_students_by_specialty('\');drain;ok(instr(output_text,'Student matches: 2')>0,'Backslash in specialty keyword is literal text');
 find_student('BOARD Duplicate');drain;ok(instr(output_text,'Student matches: 2')>0 and instr(output_text,'board.student.b@university.example')>0,'Existing student cursor now includes contact data');
 find_discipline(course_name);drain;ok(instr(output_text,'BOARD specialty 100%_\')>0 and instr(output_text,'teacher1@university.example')>0 and instr(output_text,'2025/2026')>0,'Discipline cursor prints specialty semester teacher contacts and academic year');
 academic_report('BOARD-ONE');drain;ok(instr(output_text,'board.student.a@university.example')>0 and instr(output_text,'teacher1@university.example')>0 and instr(output_text,'2025/2026')>0,'Explicit cursor includes student and grader characteristics');
 university_api.print_academic_report('BOARD-ONE');drain;ok(instr(output_text,'board.student.a@university.example')>0 and instr(output_text,'teacher1@university.example')>0 and instr(output_text,'2025/2026')>0,'FOR cursor includes student and grader characteristics');
 university_api.assign_teacher_year(teacher_a,2026,sys.odcinumberlist(curr_a,curr_b));
 select discipline_count into n from v_teacher_ranking where teacher_id=teacher_a;ok(n=2,'Another year of the same catalogue course does not inflate teacher count');
 select count(*) into n from v_academic_report where faculty_number in('BOARD-ONE','BOARD-TWO');ok(n=4,'Extra assignment year never duplicates academic grades');
 university_api.validate_rules;ok(not university_api.write_allowed,'Business rules pass and write guard is closed');
 rollback to teacher_select_validation;
 for i in 1..11 loop
  ok(dbms_lob.compare(before_rows(i),dbms_xmlgen.getxml('select * from '||table_names(i)||' order by '||row_order(i)))=0,table_names(i)||' all rows and fields restored');
 end loop;
 drain;print_report;
 dbms_output.put_line('TEACHER_SELECT_RULES_VALIDATION_PASSED: '||checks||' checks');
exception when others then rollback to teacher_select_validation;raise;
end;
/


declare n number;l_label study_years.year_label%type;
begin
 select count(*) into n from study_years where study_year_no=1 and year_label='TX_CHECK_32';
 if n<>1 then raise_application_error(-20398,'Demo lost earlier pending work: 31_teacher_select_rules_validation.sql/injected_failure');end if;
 dbms_output.put_line('TX_PASS|31_teacher_select_rules_validation.sql|injected_failure|earlier_pending_work_kept');
 rollback to transaction_case_start;
 select year_label into l_label from study_years where study_year_no=1;
 if l_label<>:tx_previous_label then raise_application_error(-20398,'Demo committed the caller transaction: 31_teacher_select_rules_validation.sql/injected_failure');end if;
 dbms_output.put_line('TX_PASS|31_teacher_select_rules_validation.sql|injected_failure|not_committed_and_restored');
exception when others then rollback to transaction_suite_start;raise;
end;
/


prompt TRANSACTION_CASE|33_select_each_table.sql|success
savepoint transaction_case_start;
begin
 select year_label into :tx_previous_label from study_years where study_year_no=1;
 update study_years set year_label='TX_CHECK_33' where study_year_no=1;
end;
/

-- Eleven base-table lists. F5 as UNIVERSITY_PROJECT. Read-only.
set define off
set serveroutput on size unlimited
set linesize 420
whenever sqlerror continue none
begin
 if user<>'UNIVERSITY_PROJECT' then raise_application_error(-20000,'Use UNIVERSITY_PROJECT.');end if;
end;
/
set pagesize 100
set null '<NULL>'
alter session set nls_date_format='YYYY-MM-DD HH24:MI:SS';
-- Each section resets its optional inputs to NULL (all records).
-- Edit a parameter assignment in the selected section to apply a filter.
column faculty_number format a12 word_wrapped
column specialty_name format a28 word_wrapped
column title_name format a20 word_wrapped
column year_label format a10 word_wrapped
column discipline_name format a30 word_wrapped
column first_name format a14 word_wrapped
column middle_name format a14 word_wrapped
column last_name format a14 word_wrapped
column email format a32 word_wrapped
column student_name format a32 word_wrapped
column teacher_name format a32 word_wrapped
column student_email format a32 word_wrapped
column phone format a18 word_wrapped
column teacher_phone format a18 word_wrapped
column teacher_email format a32 word_wrapped
column academic_year_label format a12 word_wrapped
column grade_label format a14 word_wrapped
column passing_status format a7 word_wrapped
column grade_date format a19 word_wrapped
column study_year_no format 9999
column semester_no format 9999
column term_no format 9999
column grade_value format 9999
column is_passing format 9999
column academic_year format 9999

prompt TABLE_SPECIALTIES
-- Corresponding procedure: list_specialties.
variable p_keyword varchar2(4000)
exec :p_keyword:=null;
variable l_keyword varchar2(4000)
begin
 :l_keyword:=case when trim(:p_keyword) is null then null else '%'||replace(replace(replace(upper(trim(:p_keyword)),'\','\\'),'%','\%'),'_','\_')||'%' end;
end;
/
select s.specialty_name as specialty_name
from specialties s
where (:l_keyword is null or upper(s.specialty_name) like :l_keyword escape '\')
order by s.specialty_name;

prompt TABLE_ACADEMIC_TITLES
-- Corresponding procedure: list_academic_titles.
variable p_keyword varchar2(4000)
exec :p_keyword:=null;
variable l_keyword varchar2(4000)
begin
 :l_keyword:=case when trim(:p_keyword) is null then null else '%'||replace(replace(replace(upper(trim(:p_keyword)),'\','\\'),'%','\%'),'_','\_')||'%' end;
end;
/
select a.title_name as title_name
from academic_titles a
where (:l_keyword is null or upper(a.title_name) like :l_keyword escape '\')
order by a.title_name;

prompt TABLE_STUDY_YEARS
-- Corresponding procedure: list_study_years.
variable p_keyword varchar2(4000)
exec :p_keyword:=null;
variable l_keyword varchar2(4000)
begin
 :l_keyword:=case when trim(:p_keyword) is null then null else '%'||replace(replace(replace(upper(trim(:p_keyword)),'\','\\'),'%','\%'),'_','\_')||'%' end;
end;
/
select y.study_year_no as study_year_no,
       y.year_label as year_label
from study_years y
where (:l_keyword is null or upper(y.year_label) like :l_keyword escape '\')
order by y.study_year_no;

prompt TABLE_SEMESTERS
-- Corresponding procedure: list_semesters.
variable p_year_keyword varchar2(4000)
exec :p_year_keyword:=null;
variable p_term_no number
exec :p_term_no:=null;
variable l_year_keyword varchar2(4000)
begin
 :l_year_keyword:=case when trim(:p_year_keyword) is null then null else '%'||replace(replace(replace(upper(trim(:p_year_keyword)),'\','\\'),'%','\%'),'_','\_')||'%' end;
end;
/
select s.semester_no as semester_no,
       y.year_label as year_label,
       s.study_year_no as study_year_no,
       s.term_no as term_no
from semesters s join study_years y on y.study_year_no=s.study_year_no
where (:l_year_keyword is null or upper(y.year_label) like :l_year_keyword escape '\')
  and (:p_term_no is null or s.term_no=:p_term_no)
order by s.semester_no;

prompt TABLE_GRADE_SCALE
-- Corresponding procedure: list_grade_scale.
variable p_min_grade number
exec :p_min_grade:=null;
variable p_is_passing number
exec :p_is_passing:=null;
select g.grade_value as grade_value,
       g.grade_label as grade_label,
       g.is_passing as is_passing,
       case g.is_passing when 1 then 'PASS' else 'FAIL' end as passing_status
from grade_scale g
where (:p_min_grade is null or g.grade_value>=:p_min_grade)
  and (:p_is_passing is null or g.is_passing=:p_is_passing)
order by g.grade_value;

prompt TABLE_STUDENTS
-- Corresponding procedure: list_students.
variable p_keyword varchar2(4000)
exec :p_keyword:=null;
variable p_specialty_keyword varchar2(4000)
exec :p_specialty_keyword:=null;
variable p_year_keyword varchar2(4000)
exec :p_year_keyword:=null;
variable l_keyword varchar2(4000)
begin
 :l_keyword:=case when trim(:p_keyword) is null then null else '%'||replace(replace(replace(upper(trim(:p_keyword)),'\','\\'),'%','\%'),'_','\_')||'%' end;
end;
/
variable l_specialty_keyword varchar2(4000)
begin
 :l_specialty_keyword:=case when trim(:p_specialty_keyword) is null then null else '%'||replace(replace(replace(upper(trim(:p_specialty_keyword)),'\','\\'),'%','\%'),'_','\_')||'%' end;
end;
/
variable l_year_keyword varchar2(4000)
begin
 :l_year_keyword:=case when trim(:p_year_keyword) is null then null else '%'||replace(replace(replace(upper(trim(:p_year_keyword)),'\','\\'),'%','\%'),'_','\_')||'%' end;
end;
/
select s.faculty_number as faculty_number,
       s.first_name as first_name,
       s.middle_name as middle_name,
       s.last_name as last_name,
       sp.specialty_name as specialty_name,
       y.year_label as year_label,
       s.study_year_no as study_year_no,
       s.email as email
from students s join specialties sp on sp.specialty_id=s.specialty_id
join study_years y on y.study_year_no=s.study_year_no
where (:l_keyword is null or upper(s.first_name||' '||case when s.middle_name is not null then s.middle_name||' ' end||s.last_name) like :l_keyword escape '\')
  and (:l_specialty_keyword is null or upper(sp.specialty_name) like :l_specialty_keyword escape '\')
  and (:l_year_keyword is null or upper(y.year_label) like :l_year_keyword escape '\')
order by s.last_name,s.first_name,s.middle_name,s.faculty_number;

prompt TABLE_TEACHERS
-- Corresponding procedure: list_teachers.
variable p_keyword varchar2(4000)
exec :p_keyword:=null;
variable p_title_keyword varchar2(4000)
exec :p_title_keyword:=null;
variable l_keyword varchar2(4000)
begin
 :l_keyword:=case when trim(:p_keyword) is null then null else '%'||replace(replace(replace(upper(trim(:p_keyword)),'\','\\'),'%','\%'),'_','\_')||'%' end;
end;
/
variable l_title_keyword varchar2(4000)
begin
 :l_title_keyword:=case when trim(:p_title_keyword) is null then null else '%'||replace(replace(replace(upper(trim(:p_title_keyword)),'\','\\'),'%','\%'),'_','\_')||'%' end;
end;
/
select t.first_name as first_name,
       t.middle_name as middle_name,
       t.last_name as last_name,
       a.title_name as title_name,
       t.phone as phone,
       t.email as email
from teachers t join academic_titles a on a.title_id=t.title_id
where (:l_keyword is null or upper(t.first_name||' '||case when t.middle_name is not null then t.middle_name||' ' end||t.last_name) like :l_keyword escape '\')
  and (:l_title_keyword is null or upper(a.title_name) like :l_title_keyword escape '\')
order by t.last_name,t.first_name,t.middle_name,t.email,t.teacher_id;

prompt TABLE_DISCIPLINES
-- Corresponding procedure: list_disciplines.
variable p_keyword varchar2(4000)
exec :p_keyword:=null;
variable l_keyword varchar2(4000)
begin
 :l_keyword:=case when trim(:p_keyword) is null then null else '%'||replace(replace(replace(upper(trim(:p_keyword)),'\','\\'),'%','\%'),'_','\_')||'%' end;
end;
/
select d.discipline_name as discipline_name
from disciplines d
where (:l_keyword is null or upper(d.discipline_name) like :l_keyword escape '\')
order by d.discipline_name,d.discipline_id;

prompt TABLE_CURRICULUM
-- Corresponding procedure: list_curriculum.
variable p_discipline_keyword varchar2(4000)
exec :p_discipline_keyword:=null;
variable p_specialty_keyword varchar2(4000)
exec :p_specialty_keyword:=null;
variable p_semester_no number
exec :p_semester_no:=null;
variable l_discipline_keyword varchar2(4000)
begin
 :l_discipline_keyword:=case when trim(:p_discipline_keyword) is null then null else '%'||replace(replace(replace(upper(trim(:p_discipline_keyword)),'\','\\'),'%','\%'),'_','\_')||'%' end;
end;
/
variable l_specialty_keyword varchar2(4000)
begin
 :l_specialty_keyword:=case when trim(:p_specialty_keyword) is null then null else '%'||replace(replace(replace(upper(trim(:p_specialty_keyword)),'\','\\'),'%','\%'),'_','\_')||'%' end;
end;
/
select sp.specialty_name as specialty_name,
       d.discipline_name as discipline_name,
       c.semester_no as semester_no,
       y.year_label as year_label,
       se.term_no as term_no
from curriculum c join specialties sp on sp.specialty_id=c.specialty_id
join disciplines d on d.discipline_id=c.discipline_id
join semesters se on se.semester_no=c.semester_no join study_years y on y.study_year_no=se.study_year_no
where (:l_discipline_keyword is null or upper(d.discipline_name) like :l_discipline_keyword escape '\')
  and (:l_specialty_keyword is null or upper(sp.specialty_name) like :l_specialty_keyword escape '\')
  and (:p_semester_no is null or c.semester_no=:p_semester_no)
order by sp.specialty_name,c.semester_no,d.discipline_name,c.curriculum_id;

prompt TABLE_DISCIPLINE_TEACHERS
-- Corresponding procedure: list_teaching_assignments.
variable p_discipline_keyword varchar2(4000)
exec :p_discipline_keyword:=null;
variable p_teacher_keyword varchar2(4000)
exec :p_teacher_keyword:=null;
variable p_specialty_keyword varchar2(4000)
exec :p_specialty_keyword:=null;
variable p_academic_year number
exec :p_academic_year:=null;
variable l_discipline_keyword varchar2(4000)
begin
 :l_discipline_keyword:=case when trim(:p_discipline_keyword) is null then null else '%'||replace(replace(replace(upper(trim(:p_discipline_keyword)),'\','\\'),'%','\%'),'_','\_')||'%' end;
end;
/
variable l_teacher_keyword varchar2(4000)
begin
 :l_teacher_keyword:=case when trim(:p_teacher_keyword) is null then null else '%'||replace(replace(replace(upper(trim(:p_teacher_keyword)),'\','\\'),'%','\%'),'_','\_')||'%' end;
end;
/
variable l_specialty_keyword varchar2(4000)
begin
 :l_specialty_keyword:=case when trim(:p_specialty_keyword) is null then null else '%'||replace(replace(replace(upper(trim(:p_specialty_keyword)),'\','\\'),'%','\%'),'_','\_')||'%' end;
end;
/
select d.discipline_name as discipline_name,
       sp.specialty_name as specialty_name,
       c.semester_no as semester_no,
       t.first_name||' '||case when t.middle_name is not null then t.middle_name||' ' end||t.last_name as teacher_name,
       a.title_name as title_name,
       t.phone as phone,
       t.email as email,
       dt.academic_year as academic_year,
       to_char(dt.academic_year,'FM0000')||'/'||to_char(dt.academic_year+1,'FM0000') as academic_year_label
from discipline_teachers dt join curriculum c on c.curriculum_id=dt.curriculum_id
join disciplines d on d.discipline_id=c.discipline_id join specialties sp on sp.specialty_id=c.specialty_id
join teachers t on t.teacher_id=dt.teacher_id join academic_titles a on a.title_id=t.title_id
where (:l_discipline_keyword is null or upper(d.discipline_name) like :l_discipline_keyword escape '\')
  and (:l_teacher_keyword is null or upper(t.first_name||' '||case when t.middle_name is not null then t.middle_name||' ' end||t.last_name) like :l_teacher_keyword escape '\')
  and (:l_specialty_keyword is null or upper(sp.specialty_name) like :l_specialty_keyword escape '\')
  and (:p_academic_year is null or dt.academic_year=:p_academic_year)
order by dt.academic_year,sp.specialty_name,c.semester_no,d.discipline_name,t.last_name,t.first_name,dt.curriculum_id,dt.teacher_id;

prompt TABLE_GRADES
-- Corresponding procedure: list_grades.
variable p_faculty_number varchar2(4000)
exec :p_faculty_number:=null;
variable p_discipline_keyword varchar2(4000)
exec :p_discipline_keyword:=null;
variable p_specialty_keyword varchar2(4000)
exec :p_specialty_keyword:=null;
variable p_academic_year number
exec :p_academic_year:=null;
variable p_min_grade number
exec :p_min_grade:=null;
variable l_discipline_keyword varchar2(4000)
begin
 :l_discipline_keyword:=case when trim(:p_discipline_keyword) is null then null else '%'||replace(replace(replace(upper(trim(:p_discipline_keyword)),'\','\\'),'%','\%'),'_','\_')||'%' end;
end;
/
variable l_specialty_keyword varchar2(4000)
begin
 :l_specialty_keyword:=case when trim(:p_specialty_keyword) is null then null else '%'||replace(replace(replace(upper(trim(:p_specialty_keyword)),'\','\\'),'%','\%'),'_','\_')||'%' end;
end;
/
select g.faculty_number as faculty_number,
       s.first_name||' '||case when s.middle_name is not null then s.middle_name||' ' end||s.last_name as student_name,
       s.email as student_email,
       sp.specialty_name as specialty_name,
       y.year_label as year_label,
       d.discipline_name as discipline_name,
       c.semester_no as semester_no,
       g.grade_value as grade_value,
       gs.grade_label as grade_label,
       gs.is_passing as is_passing,
       g.grade_date as grade_date,
       t.first_name||' '||case when t.middle_name is not null then t.middle_name||' ' end||t.last_name as teacher_name,
       a.title_name as title_name,
       t.phone as teacher_phone,
       t.email as teacher_email,
       g.academic_year as academic_year,
       to_char(g.academic_year,'FM0000')||'/'||to_char(g.academic_year+1,'FM0000') as academic_year_label
from grades g join students s on s.faculty_number=g.faculty_number
join curriculum c on c.curriculum_id=g.curriculum_id join disciplines d on d.discipline_id=c.discipline_id
join specialties sp on sp.specialty_id=c.specialty_id join study_years y on y.study_year_no=s.study_year_no
join grade_scale gs on gs.grade_value=g.grade_value
join teachers t on t.teacher_id=g.teacher_id join academic_titles a on a.title_id=t.title_id
where (trim(:p_faculty_number) is null or g.faculty_number=trim(:p_faculty_number))
  and (:l_discipline_keyword is null or upper(d.discipline_name) like :l_discipline_keyword escape '\')
  and (:l_specialty_keyword is null or upper(sp.specialty_name) like :l_specialty_keyword escape '\')
  and (:p_academic_year is null or g.academic_year=:p_academic_year)
  and (:p_min_grade is null or g.grade_value>=:p_min_grade)
order by s.last_name,s.first_name,g.faculty_number,c.semester_no,d.discipline_name,g.academic_year,g.curriculum_id;

prompt TABLE_SELECTS_COMPLETED: 11 lists


declare n number;l_label study_years.year_label%type;
begin
 select count(*) into n from study_years where study_year_no=1 and year_label='TX_CHECK_33';
 if n<>1 then raise_application_error(-20398,'Demo lost earlier pending work: 33_select_each_table.sql/success');end if;
 dbms_output.put_line('TX_PASS|33_select_each_table.sql|success|earlier_pending_work_kept');
 rollback to transaction_case_start;
 select year_label into l_label from study_years where study_year_no=1;
 if l_label<>:tx_previous_label then raise_application_error(-20398,'Demo committed the caller transaction: 33_select_each_table.sql/success');end if;
 dbms_output.put_line('TX_PASS|33_select_each_table.sql|success|not_committed_and_restored');
exception when others then rollback to transaction_suite_start;raise;
end;
/


prompt TRANSACTION_CASE|35_cursor_procedures_demo.sql|success
savepoint transaction_case_start;
begin
 select year_label into :tx_previous_label from study_years where study_year_no=1;
 update study_years set year_label='TX_CHECK_34' where study_year_no=1;
end;
/

-- All eleven lists, followed by filtered examples. F5 as UNIVERSITY_PROJECT.
set define off
set serveroutput on size unlimited
set linesize 420
whenever sqlerror continue none
begin
 if user<>'UNIVERSITY_PROJECT' then raise_application_error(-20000,'Use UNIVERSITY_PROJECT.');end if;
end;
/

prompt ALL_SPECIALTIES
exec list_specialties;

prompt ALL_ACADEMIC_TITLES
exec list_academic_titles;

prompt ALL_STUDY_YEARS
exec list_study_years;

prompt ALL_SEMESTERS
exec list_semesters;

prompt ALL_GRADE_SCALE
exec list_grade_scale;

prompt ALL_STUDENTS
exec list_students;

prompt ALL_TEACHERS
exec list_teachers;

prompt ALL_DISCIPLINES
exec list_disciplines;

prompt ALL_CURRICULUM
exec list_curriculum;

prompt ALL_DISCIPLINE_TEACHERS
exec list_teaching_assignments;

prompt ALL_GRADES
exec list_grades;

prompt FILTERED_SPECIALTIES
exec list_specialties('комп');

prompt FILTERED_ACADEMIC_TITLES
exec list_academic_titles('проф');

prompt FILTERED_SEMESTERS
exec list_semesters(p_term_no=>1);

prompt FILTERED_GRADE_SCALE
exec list_grade_scale(p_is_passing=>0);

prompt FILTERED_STUDENTS
exec list_students(p_specialty_keyword=>'комп');

prompt FILTERED_TEACHERS
exec list_teachers(p_title_keyword=>'професор');

prompt FILTERED_DISCIPLINES
exec list_disciplines('бази');

prompt FILTERED_CURRICULUM
exec list_curriculum(p_discipline_keyword=>'СА');

prompt FILTERED_DISCIPLINE_TEACHERS
exec list_teaching_assignments(p_academic_year=>2026);

prompt FILTERED_GRADES
exec list_grades(p_faculty_number=>'00010001',p_academic_year=>2025);

prompt TABLE_CURSOR_DEMO_COMPLETED


declare n number;l_label study_years.year_label%type;
begin
 select count(*) into n from study_years where study_year_no=1 and year_label='TX_CHECK_34';
 if n<>1 then raise_application_error(-20398,'Demo lost earlier pending work: 35_cursor_procedures_demo.sql/success');end if;
 dbms_output.put_line('TX_PASS|35_cursor_procedures_demo.sql|success|earlier_pending_work_kept');
 rollback to transaction_case_start;
 select year_label into l_label from study_years where study_year_no=1;
 if l_label<>:tx_previous_label then raise_application_error(-20398,'Demo committed the caller transaction: 35_cursor_procedures_demo.sql/success');end if;
 dbms_output.put_line('TX_PASS|35_cursor_procedures_demo.sql|success|not_committed_and_restored');
exception when others then rollback to transaction_suite_start;raise;
end;
/


prompt TRANSACTION_CASE|36_cursor_procedures_validation.sql|success
savepoint transaction_case_start;
begin
 select year_label into :tx_previous_label from study_years where study_year_no=1;
 update study_years set year_label='TX_CHECK_35' where study_year_no=1;
end;
/

set define off
set serveroutput on size unlimited
set linesize 420
whenever sqlerror continue none
begin
 if user<>'UNIVERSITY_PROJECT' then raise_application_error(-20000,'Use UNIVERSITY_PROJECT.');end if;
end;
/
declare
 checks pls_integer:=0;
 lines dbms_output.chararr;nlines integer;output_text clob;row_count number;n number;
 log_text clob;new_id number;
 type t_snapshots is table of clob index by pls_integer;before_rows t_snapshots;
 procedure ok(b boolean,message varchar2) is
 begin
  if b is null or not b then raise_application_error(-20290,message);end if;
  checks:=checks+1;log_text:=log_text||'PASS: '||message||chr(10);
 end;
 procedure capture(p_call varchar2) is
 begin
  nlines:=10000;dbms_output.get_lines(lines,nlines);
  execute immediate 'begin '||p_call||';end;';
  nlines:=10000;dbms_output.get_lines(lines,nlines);output_text:=null;row_count:=0;
  for i in 1..nlines loop
   if substr(lines(i),1,4)='ROW|' then row_count:=row_count+1;end if;
   output_text:=output_text||lines(i)||chr(10);
  end loop;
 end;
 procedure rejects(p_call varchar2,wanted number,message varchar2) is actual number:=0;
 begin
  begin execute immediate 'begin '||p_call||';end;';exception when others then actual:=sqlcode;end;
  ok(actual=wanted,message);
 end;
begin
 savepoint table_cursor_validation;
 before_rows(1):=dbms_xmlgen.getxml('select * from SPECIALTIES order by specialty_id');
 before_rows(2):=dbms_xmlgen.getxml('select * from ACADEMIC_TITLES order by title_id');
 before_rows(3):=dbms_xmlgen.getxml('select * from STUDY_YEARS order by study_year_no');
 before_rows(4):=dbms_xmlgen.getxml('select * from SEMESTERS order by semester_no');
 before_rows(5):=dbms_xmlgen.getxml('select * from GRADE_SCALE order by grade_value');
 before_rows(6):=dbms_xmlgen.getxml('select * from STUDENTS order by faculty_number');
 before_rows(7):=dbms_xmlgen.getxml('select * from TEACHERS order by teacher_id');
 before_rows(8):=dbms_xmlgen.getxml('select * from DISCIPLINES order by discipline_id');
 before_rows(9):=dbms_xmlgen.getxml('select * from CURRICULUM order by curriculum_id');
 before_rows(10):=dbms_xmlgen.getxml('select * from DISCIPLINE_TEACHERS order by curriculum_id,teacher_id,academic_year');
 before_rows(11):=dbms_xmlgen.getxml('select * from GRADES order by faculty_number,curriculum_id');
 select count(*) into n from SPECIALTIES;
 capture('list_specialties');
 ok(row_count=n,'SPECIALTIES: one result per base row');
 ok(instr(output_text,'ROWS|SPECIALTIES|'||to_char(n,'TM9'))>0,'SPECIALTIES: correct empty/nonempty summary');
 capture('list_specialties(p_keyword=>''   '')');ok(row_count=n,'list_specialties: blank p_keyword lists all rows');
 rejects('list_specialties(p_keyword=>rpad(''x'',1001,''x''))',-20200,'list_specialties: oversized p_keyword rejected');
 select count(*) into n from ACADEMIC_TITLES;
 capture('list_academic_titles');
 ok(row_count=n,'ACADEMIC_TITLES: one result per base row');
 ok(instr(output_text,'ROWS|ACADEMIC_TITLES|'||to_char(n,'TM9'))>0,'ACADEMIC_TITLES: correct empty/nonempty summary');
 capture('list_academic_titles(p_keyword=>''   '')');ok(row_count=n,'list_academic_titles: blank p_keyword lists all rows');
 rejects('list_academic_titles(p_keyword=>rpad(''x'',1001,''x''))',-20200,'list_academic_titles: oversized p_keyword rejected');
 select count(*) into n from STUDY_YEARS;
 capture('list_study_years');
 ok(row_count=n,'STUDY_YEARS: one result per base row');
 ok(instr(output_text,'ROWS|STUDY_YEARS|'||to_char(n,'TM9'))>0,'STUDY_YEARS: correct empty/nonempty summary');
 capture('list_study_years(p_keyword=>''   '')');ok(row_count=n,'list_study_years: blank p_keyword lists all rows');
 rejects('list_study_years(p_keyword=>rpad(''x'',1001,''x''))',-20200,'list_study_years: oversized p_keyword rejected');
 select count(*) into n from SEMESTERS;
 capture('list_semesters');
 ok(row_count=n,'SEMESTERS: one result per base row');
 ok(instr(output_text,'ROWS|SEMESTERS|'||to_char(n,'TM9'))>0,'SEMESTERS: correct empty/nonempty summary');
 capture('list_semesters(p_year_keyword=>''   '')');ok(row_count=n,'list_semesters: blank p_year_keyword lists all rows');
 rejects('list_semesters(p_year_keyword=>rpad(''x'',1001,''x''))',-20200,'list_semesters: oversized p_year_keyword rejected');
 select count(*) into n from GRADE_SCALE;
 capture('list_grade_scale');
 ok(row_count=n,'GRADE_SCALE: one result per base row');
 ok(instr(output_text,'ROWS|GRADE_SCALE|'||to_char(n,'TM9'))>0,'GRADE_SCALE: correct empty/nonempty summary');
 select count(*) into n from STUDENTS;
 capture('list_students');
 ok(row_count=n,'STUDENTS: one result per base row');
 ok(instr(output_text,'ROWS|STUDENTS|'||to_char(n,'TM9'))>0,'STUDENTS: correct empty/nonempty summary');
 capture('list_students(p_keyword=>''   '')');ok(row_count=n,'list_students: blank p_keyword lists all rows');
 rejects('list_students(p_keyword=>rpad(''x'',1001,''x''))',-20200,'list_students: oversized p_keyword rejected');
 capture('list_students(p_specialty_keyword=>''   '')');ok(row_count=n,'list_students: blank p_specialty_keyword lists all rows');
 rejects('list_students(p_specialty_keyword=>rpad(''x'',1001,''x''))',-20200,'list_students: oversized p_specialty_keyword rejected');
 capture('list_students(p_year_keyword=>''   '')');ok(row_count=n,'list_students: blank p_year_keyword lists all rows');
 rejects('list_students(p_year_keyword=>rpad(''x'',1001,''x''))',-20200,'list_students: oversized p_year_keyword rejected');
 select count(*) into n from TEACHERS;
 capture('list_teachers');
 ok(row_count=n,'TEACHERS: one result per base row');
 ok(instr(output_text,'ROWS|TEACHERS|'||to_char(n,'TM9'))>0,'TEACHERS: correct empty/nonempty summary');
 capture('list_teachers(p_keyword=>''   '')');ok(row_count=n,'list_teachers: blank p_keyword lists all rows');
 rejects('list_teachers(p_keyword=>rpad(''x'',1001,''x''))',-20200,'list_teachers: oversized p_keyword rejected');
 capture('list_teachers(p_title_keyword=>''   '')');ok(row_count=n,'list_teachers: blank p_title_keyword lists all rows');
 rejects('list_teachers(p_title_keyword=>rpad(''x'',1001,''x''))',-20200,'list_teachers: oversized p_title_keyword rejected');
 select count(*) into n from DISCIPLINES;
 capture('list_disciplines');
 ok(row_count=n,'DISCIPLINES: one result per base row');
 ok(instr(output_text,'ROWS|DISCIPLINES|'||to_char(n,'TM9'))>0,'DISCIPLINES: correct empty/nonempty summary');
 capture('list_disciplines(p_keyword=>''   '')');ok(row_count=n,'list_disciplines: blank p_keyword lists all rows');
 rejects('list_disciplines(p_keyword=>rpad(''x'',1001,''x''))',-20200,'list_disciplines: oversized p_keyword rejected');
 select count(*) into n from CURRICULUM;
 capture('list_curriculum');
 ok(row_count=n,'CURRICULUM: one result per base row');
 ok(instr(output_text,'ROWS|CURRICULUM|'||to_char(n,'TM9'))>0,'CURRICULUM: correct empty/nonempty summary');
 capture('list_curriculum(p_discipline_keyword=>''   '')');ok(row_count=n,'list_curriculum: blank p_discipline_keyword lists all rows');
 rejects('list_curriculum(p_discipline_keyword=>rpad(''x'',1001,''x''))',-20200,'list_curriculum: oversized p_discipline_keyword rejected');
 capture('list_curriculum(p_specialty_keyword=>''   '')');ok(row_count=n,'list_curriculum: blank p_specialty_keyword lists all rows');
 rejects('list_curriculum(p_specialty_keyword=>rpad(''x'',1001,''x''))',-20200,'list_curriculum: oversized p_specialty_keyword rejected');
 select count(*) into n from DISCIPLINE_TEACHERS;
 capture('list_teaching_assignments');
 ok(row_count=n,'DISCIPLINE_TEACHERS: one result per base row');
 ok(instr(output_text,'ROWS|DISCIPLINE_TEACHERS|'||to_char(n,'TM9'))>0,'DISCIPLINE_TEACHERS: correct empty/nonempty summary');
 capture('list_teaching_assignments(p_discipline_keyword=>''   '')');ok(row_count=n,'list_teaching_assignments: blank p_discipline_keyword lists all rows');
 rejects('list_teaching_assignments(p_discipline_keyword=>rpad(''x'',1001,''x''))',-20200,'list_teaching_assignments: oversized p_discipline_keyword rejected');
 capture('list_teaching_assignments(p_teacher_keyword=>''   '')');ok(row_count=n,'list_teaching_assignments: blank p_teacher_keyword lists all rows');
 rejects('list_teaching_assignments(p_teacher_keyword=>rpad(''x'',1001,''x''))',-20200,'list_teaching_assignments: oversized p_teacher_keyword rejected');
 capture('list_teaching_assignments(p_specialty_keyword=>''   '')');ok(row_count=n,'list_teaching_assignments: blank p_specialty_keyword lists all rows');
 rejects('list_teaching_assignments(p_specialty_keyword=>rpad(''x'',1001,''x''))',-20200,'list_teaching_assignments: oversized p_specialty_keyword rejected');
 select count(*) into n from GRADES;
 capture('list_grades');
 ok(row_count=n,'GRADES: one result per base row');
 ok(instr(output_text,'ROWS|GRADES|'||to_char(n,'TM9'))>0,'GRADES: correct empty/nonempty summary');
 capture('list_grades(p_discipline_keyword=>''   '')');ok(row_count=n,'list_grades: blank p_discipline_keyword lists all rows');
 rejects('list_grades(p_discipline_keyword=>rpad(''x'',1001,''x''))',-20200,'list_grades: oversized p_discipline_keyword rejected');
 capture('list_grades(p_specialty_keyword=>''   '')');ok(row_count=n,'list_grades: blank p_specialty_keyword lists all rows');
 rejects('list_grades(p_specialty_keyword=>rpad(''x'',1001,''x''))',-20200,'list_grades: oversized p_specialty_keyword rejected');

 insert into specialties(specialty_name) values('LIST 100%_\') returning specialty_id into new_id;
 capture('list_specialties(''100%'')');ok(row_count=1,'Literal percent does not become a wildcard');
 capture('list_specialties(''_'')');ok(row_count=1,'Literal underscore does not become a wildcard');
 capture('list_specialties(''\'')');ok(row_count=1,'Literal backslash is escaped');
 capture('list_specialties(''list 100'')');ok(row_count=1,'Case-insensitive keyword search');
 capture('list_specialties(''LIST-MISSING-983144'')');ok(row_count=0 and instr(output_text,'ROWS|SPECIALTIES|0')>0,'Empty search reports zero rows');
 capture('list_specialties(chr(39)||'' or 1=1 --'')');ok(row_count=0,'Apostrophe input remains literal data');
 capture('list_students(p_specialty_keyword=>unistr(''\041a\043e\043c\043f''))');
 select count(*) into n from students s join specialties sp on sp.specialty_id=s.specialty_id where sp.specialty_name like unistr('%\041a\043e\043c\043f%');
 ok(row_count=n and n>0,'Student specialty filter uses the related name');
 capture('list_teachers(p_title_keyword=>unistr(''\043f\0440\043e\0444''))');
 select count(*) into n from teachers t join academic_titles a on a.title_id=t.title_id where a.title_name like unistr('%\043f\0440\043e\0444%');
 ok(row_count=n and n>0,'Teacher title filter uses the related name');
 capture('list_semesters(p_term_no=>1)');select count(*) into n from semesters where term_no=1;ok(row_count=n,'Semester term filter');
 capture('list_grade_scale(p_is_passing=>0)');ok(row_count=1 and instr(output_text,'grade_value=2')>0,'Failed grade-scale filter');
 capture('list_curriculum(p_semester_no=>6)');select count(*) into n from curriculum where semester_no=6;ok(row_count=n,'Curriculum semester filter');
 capture('list_teaching_assignments(p_academic_year=>2026)');select count(*) into n from discipline_teachers where academic_year=2026;ok(row_count=n,'Assignment year filter');
 capture('list_grades(p_faculty_number=>''00010001'',p_academic_year=>2025)');
 select count(*) into n from grades where faculty_number='00010001' and academic_year=2025;
 ok(row_count=n and n>0,'Grade faculty number and historical year filter');
 ok(instr(output_text,'teacher_email=teacher1@university.example')>0 and instr(output_text,'academic_year_label=2025/2026')>0,'Grade output identifies historical grader and year');
 capture('list_grades(p_faculty_number=>''00010001'',p_academic_year=>2026)');ok(row_count=0,'Different academic year does not leak historical grades');
 capture('list_grades(p_min_grade=>6)');select count(*) into n from grades where grade_value=6;ok(row_count=n,'Grade minimum filter');
 rejects('list_semesters(p_term_no=>3)',-20201,'Invalid term rejected');
 rejects('list_grade_scale(p_is_passing=>2)',-20201,'Invalid passing flag rejected');
 rejects('list_grades(p_academic_year=>2026.5)',-20201,'Fractional academic year rejected');
 rejects('list_grades(p_academic_year=>1899)',-20201,'Out-of-range academic year rejected');
 rejects('list_grades(p_min_grade=>7)',-20201,'Invalid minimum grade rejected');
 rejects('list_curriculum(p_semester_no=>1.5)',-20201,'Fractional semester rejected');
 rollback to table_cursor_validation;
 ok(dbms_lob.compare(before_rows(1),dbms_xmlgen.getxml('select * from SPECIALTIES order by specialty_id'))=0,'SPECIALTIES: all rows and fields preserved');
 ok(dbms_lob.compare(before_rows(2),dbms_xmlgen.getxml('select * from ACADEMIC_TITLES order by title_id'))=0,'ACADEMIC_TITLES: all rows and fields preserved');
 ok(dbms_lob.compare(before_rows(3),dbms_xmlgen.getxml('select * from STUDY_YEARS order by study_year_no'))=0,'STUDY_YEARS: all rows and fields preserved');
 ok(dbms_lob.compare(before_rows(4),dbms_xmlgen.getxml('select * from SEMESTERS order by semester_no'))=0,'SEMESTERS: all rows and fields preserved');
 ok(dbms_lob.compare(before_rows(5),dbms_xmlgen.getxml('select * from GRADE_SCALE order by grade_value'))=0,'GRADE_SCALE: all rows and fields preserved');
 ok(dbms_lob.compare(before_rows(6),dbms_xmlgen.getxml('select * from STUDENTS order by faculty_number'))=0,'STUDENTS: all rows and fields preserved');
 ok(dbms_lob.compare(before_rows(7),dbms_xmlgen.getxml('select * from TEACHERS order by teacher_id'))=0,'TEACHERS: all rows and fields preserved');
 ok(dbms_lob.compare(before_rows(8),dbms_xmlgen.getxml('select * from DISCIPLINES order by discipline_id'))=0,'DISCIPLINES: all rows and fields preserved');
 ok(dbms_lob.compare(before_rows(9),dbms_xmlgen.getxml('select * from CURRICULUM order by curriculum_id'))=0,'CURRICULUM: all rows and fields preserved');
 ok(dbms_lob.compare(before_rows(10),dbms_xmlgen.getxml('select * from DISCIPLINE_TEACHERS order by curriculum_id,teacher_id,academic_year'))=0,'DISCIPLINE_TEACHERS: all rows and fields preserved');
 ok(dbms_lob.compare(before_rows(11),dbms_xmlgen.getxml('select * from GRADES order by faculty_number,curriculum_id'))=0,'GRADES: all rows and fields preserved');

 select count(*) into n from specialties where specialty_id=new_id;ok(n=0,'Temporary literal-keyword fixture rolled back');
 select count(*) into n from user_objects where status<>'VALID';ok(n=0,'All database objects remain VALID');
 for i in 0..trunc((dbms_lob.getlength(log_text)-1)/8000) loop dbms_output.put_line(dbms_lob.substr(log_text,8000,1+i*8000));end loop;
 dbms_output.put_line('TABLE_CURSOR_VALIDATION_PASSED: '||checks||' checks');
exception when others then rollback to table_cursor_validation;raise;
end;
/


declare n number;l_label study_years.year_label%type;
begin
 select count(*) into n from study_years where study_year_no=1 and year_label='TX_CHECK_35';
 if n<>1 then raise_application_error(-20398,'Demo lost earlier pending work: 36_cursor_procedures_validation.sql/success');end if;
 dbms_output.put_line('TX_PASS|36_cursor_procedures_validation.sql|success|earlier_pending_work_kept');
 rollback to transaction_case_start;
 select year_label into l_label from study_years where study_year_no=1;
 if l_label<>:tx_previous_label then raise_application_error(-20398,'Demo committed the caller transaction: 36_cursor_procedures_validation.sql/success');end if;
 dbms_output.put_line('TX_PASS|36_cursor_procedures_validation.sql|success|not_committed_and_restored');
exception when others then rollback to transaction_suite_start;raise;
end;
/


prompt TRANSACTION_CASE|36_cursor_procedures_validation.sql|injected_failure
savepoint transaction_case_start;
begin
 select year_label into :tx_previous_label from study_years where study_year_no=1;
 update study_years set year_label='TX_CHECK_36' where study_year_no=1;
end;
/

set define off
set serveroutput on size unlimited
set linesize 420
whenever sqlerror continue none
begin
 if user<>'UNIVERSITY_PROJECT' then raise_application_error(-20000,'Use UNIVERSITY_PROJECT.');end if;
end;
/
declare
 checks pls_integer:=0;
 lines dbms_output.chararr;nlines integer;output_text clob;row_count number;n number;
 log_text clob;new_id number;
 type t_snapshots is table of clob index by pls_integer;before_rows t_snapshots;
 procedure ok(b boolean,message varchar2) is
 begin
  if b is null or not b then raise_application_error(-20290,message);end if;
  checks:=checks+1;log_text:=log_text||'PASS: '||message||chr(10);
 end;
 procedure capture(p_call varchar2) is
 begin
  nlines:=10000;dbms_output.get_lines(lines,nlines);
  execute immediate 'begin '||p_call||';end;';
  nlines:=10000;dbms_output.get_lines(lines,nlines);output_text:=null;row_count:=0;
  for i in 1..nlines loop
   if substr(lines(i),1,4)='ROW|' then row_count:=row_count+1;end if;
   output_text:=output_text||lines(i)||chr(10);
  end loop;
 end;
 procedure rejects(p_call varchar2,wanted number,message varchar2) is actual number:=0;
 begin
  begin execute immediate 'begin '||p_call||';end;';exception when others then actual:=sqlcode;end;
  ok(actual=wanted,message);
 end;
begin
 savepoint table_cursor_validation;
 raise_application_error(-20399,'Injected demo failure');

 before_rows(1):=dbms_xmlgen.getxml('select * from SPECIALTIES order by specialty_id');
 before_rows(2):=dbms_xmlgen.getxml('select * from ACADEMIC_TITLES order by title_id');
 before_rows(3):=dbms_xmlgen.getxml('select * from STUDY_YEARS order by study_year_no');
 before_rows(4):=dbms_xmlgen.getxml('select * from SEMESTERS order by semester_no');
 before_rows(5):=dbms_xmlgen.getxml('select * from GRADE_SCALE order by grade_value');
 before_rows(6):=dbms_xmlgen.getxml('select * from STUDENTS order by faculty_number');
 before_rows(7):=dbms_xmlgen.getxml('select * from TEACHERS order by teacher_id');
 before_rows(8):=dbms_xmlgen.getxml('select * from DISCIPLINES order by discipline_id');
 before_rows(9):=dbms_xmlgen.getxml('select * from CURRICULUM order by curriculum_id');
 before_rows(10):=dbms_xmlgen.getxml('select * from DISCIPLINE_TEACHERS order by curriculum_id,teacher_id,academic_year');
 before_rows(11):=dbms_xmlgen.getxml('select * from GRADES order by faculty_number,curriculum_id');
 select count(*) into n from SPECIALTIES;
 capture('list_specialties');
 ok(row_count=n,'SPECIALTIES: one result per base row');
 ok(instr(output_text,'ROWS|SPECIALTIES|'||to_char(n,'TM9'))>0,'SPECIALTIES: correct empty/nonempty summary');
 capture('list_specialties(p_keyword=>''   '')');ok(row_count=n,'list_specialties: blank p_keyword lists all rows');
 rejects('list_specialties(p_keyword=>rpad(''x'',1001,''x''))',-20200,'list_specialties: oversized p_keyword rejected');
 select count(*) into n from ACADEMIC_TITLES;
 capture('list_academic_titles');
 ok(row_count=n,'ACADEMIC_TITLES: one result per base row');
 ok(instr(output_text,'ROWS|ACADEMIC_TITLES|'||to_char(n,'TM9'))>0,'ACADEMIC_TITLES: correct empty/nonempty summary');
 capture('list_academic_titles(p_keyword=>''   '')');ok(row_count=n,'list_academic_titles: blank p_keyword lists all rows');
 rejects('list_academic_titles(p_keyword=>rpad(''x'',1001,''x''))',-20200,'list_academic_titles: oversized p_keyword rejected');
 select count(*) into n from STUDY_YEARS;
 capture('list_study_years');
 ok(row_count=n,'STUDY_YEARS: one result per base row');
 ok(instr(output_text,'ROWS|STUDY_YEARS|'||to_char(n,'TM9'))>0,'STUDY_YEARS: correct empty/nonempty summary');
 capture('list_study_years(p_keyword=>''   '')');ok(row_count=n,'list_study_years: blank p_keyword lists all rows');
 rejects('list_study_years(p_keyword=>rpad(''x'',1001,''x''))',-20200,'list_study_years: oversized p_keyword rejected');
 select count(*) into n from SEMESTERS;
 capture('list_semesters');
 ok(row_count=n,'SEMESTERS: one result per base row');
 ok(instr(output_text,'ROWS|SEMESTERS|'||to_char(n,'TM9'))>0,'SEMESTERS: correct empty/nonempty summary');
 capture('list_semesters(p_year_keyword=>''   '')');ok(row_count=n,'list_semesters: blank p_year_keyword lists all rows');
 rejects('list_semesters(p_year_keyword=>rpad(''x'',1001,''x''))',-20200,'list_semesters: oversized p_year_keyword rejected');
 select count(*) into n from GRADE_SCALE;
 capture('list_grade_scale');
 ok(row_count=n,'GRADE_SCALE: one result per base row');
 ok(instr(output_text,'ROWS|GRADE_SCALE|'||to_char(n,'TM9'))>0,'GRADE_SCALE: correct empty/nonempty summary');
 select count(*) into n from STUDENTS;
 capture('list_students');
 ok(row_count=n,'STUDENTS: one result per base row');
 ok(instr(output_text,'ROWS|STUDENTS|'||to_char(n,'TM9'))>0,'STUDENTS: correct empty/nonempty summary');
 capture('list_students(p_keyword=>''   '')');ok(row_count=n,'list_students: blank p_keyword lists all rows');
 rejects('list_students(p_keyword=>rpad(''x'',1001,''x''))',-20200,'list_students: oversized p_keyword rejected');
 capture('list_students(p_specialty_keyword=>''   '')');ok(row_count=n,'list_students: blank p_specialty_keyword lists all rows');
 rejects('list_students(p_specialty_keyword=>rpad(''x'',1001,''x''))',-20200,'list_students: oversized p_specialty_keyword rejected');
 capture('list_students(p_year_keyword=>''   '')');ok(row_count=n,'list_students: blank p_year_keyword lists all rows');
 rejects('list_students(p_year_keyword=>rpad(''x'',1001,''x''))',-20200,'list_students: oversized p_year_keyword rejected');
 select count(*) into n from TEACHERS;
 capture('list_teachers');
 ok(row_count=n,'TEACHERS: one result per base row');
 ok(instr(output_text,'ROWS|TEACHERS|'||to_char(n,'TM9'))>0,'TEACHERS: correct empty/nonempty summary');
 capture('list_teachers(p_keyword=>''   '')');ok(row_count=n,'list_teachers: blank p_keyword lists all rows');
 rejects('list_teachers(p_keyword=>rpad(''x'',1001,''x''))',-20200,'list_teachers: oversized p_keyword rejected');
 capture('list_teachers(p_title_keyword=>''   '')');ok(row_count=n,'list_teachers: blank p_title_keyword lists all rows');
 rejects('list_teachers(p_title_keyword=>rpad(''x'',1001,''x''))',-20200,'list_teachers: oversized p_title_keyword rejected');
 select count(*) into n from DISCIPLINES;
 capture('list_disciplines');
 ok(row_count=n,'DISCIPLINES: one result per base row');
 ok(instr(output_text,'ROWS|DISCIPLINES|'||to_char(n,'TM9'))>0,'DISCIPLINES: correct empty/nonempty summary');
 capture('list_disciplines(p_keyword=>''   '')');ok(row_count=n,'list_disciplines: blank p_keyword lists all rows');
 rejects('list_disciplines(p_keyword=>rpad(''x'',1001,''x''))',-20200,'list_disciplines: oversized p_keyword rejected');
 select count(*) into n from CURRICULUM;
 capture('list_curriculum');
 ok(row_count=n,'CURRICULUM: one result per base row');
 ok(instr(output_text,'ROWS|CURRICULUM|'||to_char(n,'TM9'))>0,'CURRICULUM: correct empty/nonempty summary');
 capture('list_curriculum(p_discipline_keyword=>''   '')');ok(row_count=n,'list_curriculum: blank p_discipline_keyword lists all rows');
 rejects('list_curriculum(p_discipline_keyword=>rpad(''x'',1001,''x''))',-20200,'list_curriculum: oversized p_discipline_keyword rejected');
 capture('list_curriculum(p_specialty_keyword=>''   '')');ok(row_count=n,'list_curriculum: blank p_specialty_keyword lists all rows');
 rejects('list_curriculum(p_specialty_keyword=>rpad(''x'',1001,''x''))',-20200,'list_curriculum: oversized p_specialty_keyword rejected');
 select count(*) into n from DISCIPLINE_TEACHERS;
 capture('list_teaching_assignments');
 ok(row_count=n,'DISCIPLINE_TEACHERS: one result per base row');
 ok(instr(output_text,'ROWS|DISCIPLINE_TEACHERS|'||to_char(n,'TM9'))>0,'DISCIPLINE_TEACHERS: correct empty/nonempty summary');
 capture('list_teaching_assignments(p_discipline_keyword=>''   '')');ok(row_count=n,'list_teaching_assignments: blank p_discipline_keyword lists all rows');
 rejects('list_teaching_assignments(p_discipline_keyword=>rpad(''x'',1001,''x''))',-20200,'list_teaching_assignments: oversized p_discipline_keyword rejected');
 capture('list_teaching_assignments(p_teacher_keyword=>''   '')');ok(row_count=n,'list_teaching_assignments: blank p_teacher_keyword lists all rows');
 rejects('list_teaching_assignments(p_teacher_keyword=>rpad(''x'',1001,''x''))',-20200,'list_teaching_assignments: oversized p_teacher_keyword rejected');
 capture('list_teaching_assignments(p_specialty_keyword=>''   '')');ok(row_count=n,'list_teaching_assignments: blank p_specialty_keyword lists all rows');
 rejects('list_teaching_assignments(p_specialty_keyword=>rpad(''x'',1001,''x''))',-20200,'list_teaching_assignments: oversized p_specialty_keyword rejected');
 select count(*) into n from GRADES;
 capture('list_grades');
 ok(row_count=n,'GRADES: one result per base row');
 ok(instr(output_text,'ROWS|GRADES|'||to_char(n,'TM9'))>0,'GRADES: correct empty/nonempty summary');
 capture('list_grades(p_discipline_keyword=>''   '')');ok(row_count=n,'list_grades: blank p_discipline_keyword lists all rows');
 rejects('list_grades(p_discipline_keyword=>rpad(''x'',1001,''x''))',-20200,'list_grades: oversized p_discipline_keyword rejected');
 capture('list_grades(p_specialty_keyword=>''   '')');ok(row_count=n,'list_grades: blank p_specialty_keyword lists all rows');
 rejects('list_grades(p_specialty_keyword=>rpad(''x'',1001,''x''))',-20200,'list_grades: oversized p_specialty_keyword rejected');

 insert into specialties(specialty_name) values('LIST 100%_\') returning specialty_id into new_id;
 capture('list_specialties(''100%'')');ok(row_count=1,'Literal percent does not become a wildcard');
 capture('list_specialties(''_'')');ok(row_count=1,'Literal underscore does not become a wildcard');
 capture('list_specialties(''\'')');ok(row_count=1,'Literal backslash is escaped');
 capture('list_specialties(''list 100'')');ok(row_count=1,'Case-insensitive keyword search');
 capture('list_specialties(''LIST-MISSING-983144'')');ok(row_count=0 and instr(output_text,'ROWS|SPECIALTIES|0')>0,'Empty search reports zero rows');
 capture('list_specialties(chr(39)||'' or 1=1 --'')');ok(row_count=0,'Apostrophe input remains literal data');
 capture('list_students(p_specialty_keyword=>unistr(''\041a\043e\043c\043f''))');
 select count(*) into n from students s join specialties sp on sp.specialty_id=s.specialty_id where sp.specialty_name like unistr('%\041a\043e\043c\043f%');
 ok(row_count=n and n>0,'Student specialty filter uses the related name');
 capture('list_teachers(p_title_keyword=>unistr(''\043f\0440\043e\0444''))');
 select count(*) into n from teachers t join academic_titles a on a.title_id=t.title_id where a.title_name like unistr('%\043f\0440\043e\0444%');
 ok(row_count=n and n>0,'Teacher title filter uses the related name');
 capture('list_semesters(p_term_no=>1)');select count(*) into n from semesters where term_no=1;ok(row_count=n,'Semester term filter');
 capture('list_grade_scale(p_is_passing=>0)');ok(row_count=1 and instr(output_text,'grade_value=2')>0,'Failed grade-scale filter');
 capture('list_curriculum(p_semester_no=>6)');select count(*) into n from curriculum where semester_no=6;ok(row_count=n,'Curriculum semester filter');
 capture('list_teaching_assignments(p_academic_year=>2026)');select count(*) into n from discipline_teachers where academic_year=2026;ok(row_count=n,'Assignment year filter');
 capture('list_grades(p_faculty_number=>''00010001'',p_academic_year=>2025)');
 select count(*) into n from grades where faculty_number='00010001' and academic_year=2025;
 ok(row_count=n and n>0,'Grade faculty number and historical year filter');
 ok(instr(output_text,'teacher_email=teacher1@university.example')>0 and instr(output_text,'academic_year_label=2025/2026')>0,'Grade output identifies historical grader and year');
 capture('list_grades(p_faculty_number=>''00010001'',p_academic_year=>2026)');ok(row_count=0,'Different academic year does not leak historical grades');
 capture('list_grades(p_min_grade=>6)');select count(*) into n from grades where grade_value=6;ok(row_count=n,'Grade minimum filter');
 rejects('list_semesters(p_term_no=>3)',-20201,'Invalid term rejected');
 rejects('list_grade_scale(p_is_passing=>2)',-20201,'Invalid passing flag rejected');
 rejects('list_grades(p_academic_year=>2026.5)',-20201,'Fractional academic year rejected');
 rejects('list_grades(p_academic_year=>1899)',-20201,'Out-of-range academic year rejected');
 rejects('list_grades(p_min_grade=>7)',-20201,'Invalid minimum grade rejected');
 rejects('list_curriculum(p_semester_no=>1.5)',-20201,'Fractional semester rejected');
 rollback to table_cursor_validation;
 ok(dbms_lob.compare(before_rows(1),dbms_xmlgen.getxml('select * from SPECIALTIES order by specialty_id'))=0,'SPECIALTIES: all rows and fields preserved');
 ok(dbms_lob.compare(before_rows(2),dbms_xmlgen.getxml('select * from ACADEMIC_TITLES order by title_id'))=0,'ACADEMIC_TITLES: all rows and fields preserved');
 ok(dbms_lob.compare(before_rows(3),dbms_xmlgen.getxml('select * from STUDY_YEARS order by study_year_no'))=0,'STUDY_YEARS: all rows and fields preserved');
 ok(dbms_lob.compare(before_rows(4),dbms_xmlgen.getxml('select * from SEMESTERS order by semester_no'))=0,'SEMESTERS: all rows and fields preserved');
 ok(dbms_lob.compare(before_rows(5),dbms_xmlgen.getxml('select * from GRADE_SCALE order by grade_value'))=0,'GRADE_SCALE: all rows and fields preserved');
 ok(dbms_lob.compare(before_rows(6),dbms_xmlgen.getxml('select * from STUDENTS order by faculty_number'))=0,'STUDENTS: all rows and fields preserved');
 ok(dbms_lob.compare(before_rows(7),dbms_xmlgen.getxml('select * from TEACHERS order by teacher_id'))=0,'TEACHERS: all rows and fields preserved');
 ok(dbms_lob.compare(before_rows(8),dbms_xmlgen.getxml('select * from DISCIPLINES order by discipline_id'))=0,'DISCIPLINES: all rows and fields preserved');
 ok(dbms_lob.compare(before_rows(9),dbms_xmlgen.getxml('select * from CURRICULUM order by curriculum_id'))=0,'CURRICULUM: all rows and fields preserved');
 ok(dbms_lob.compare(before_rows(10),dbms_xmlgen.getxml('select * from DISCIPLINE_TEACHERS order by curriculum_id,teacher_id,academic_year'))=0,'DISCIPLINE_TEACHERS: all rows and fields preserved');
 ok(dbms_lob.compare(before_rows(11),dbms_xmlgen.getxml('select * from GRADES order by faculty_number,curriculum_id'))=0,'GRADES: all rows and fields preserved');

 select count(*) into n from specialties where specialty_id=new_id;ok(n=0,'Temporary literal-keyword fixture rolled back');
 select count(*) into n from user_objects where status<>'VALID';ok(n=0,'All database objects remain VALID');
 for i in 0..trunc((dbms_lob.getlength(log_text)-1)/8000) loop dbms_output.put_line(dbms_lob.substr(log_text,8000,1+i*8000));end loop;
 dbms_output.put_line('TABLE_CURSOR_VALIDATION_PASSED: '||checks||' checks');
exception when others then rollback to table_cursor_validation;raise;
end;
/


declare n number;l_label study_years.year_label%type;
begin
 select count(*) into n from study_years where study_year_no=1 and year_label='TX_CHECK_36';
 if n<>1 then raise_application_error(-20398,'Demo lost earlier pending work: 36_cursor_procedures_validation.sql/injected_failure');end if;
 dbms_output.put_line('TX_PASS|36_cursor_procedures_validation.sql|injected_failure|earlier_pending_work_kept');
 rollback to transaction_case_start;
 select year_label into l_label from study_years where study_year_no=1;
 if l_label<>:tx_previous_label then raise_application_error(-20398,'Demo committed the caller transaction: 36_cursor_procedures_validation.sql/injected_failure');end if;
 dbms_output.put_line('TX_PASS|36_cursor_procedures_validation.sql|injected_failure|not_committed_and_restored');
exception when others then rollback to transaction_suite_start;raise;
end;
/


prompt TRANSACTION_CASE|38_standalone_crud_validation.sql|success
savepoint transaction_case_start;
begin
 select year_label into :tx_previous_label from study_years where study_year_no=1;
 update study_years set year_label='TX_CHECK_37' where study_year_no=1;
end;
/

-- Stored procedure CRUD: C=INSERT, R=SELECT, U=UPDATE, D=DELETE: one actual operation of each kind
-- for all eleven tables. Protected tables are changed through UNIVERSITY_API.
-- Run with F5 in SQL Developer after installing the current 02_programs.sql.
-- No COMMIT or DDL. Own changes are rolled back; caller's earlier work is kept.
-- Sequences advance normally even when table changes are rolled back.
set define off
set serveroutput on size unlimited
whenever sqlerror continue none

declare
    l_checks pls_integer:=0;
    l_id number; l_year number; l_sem number; l_title number; l_specialty number;
    l_teacher number; l_other number; l_fixture_teacher number; l_discipline number; l_curriculum number; l_temp_specialty number;
    l_courses sys.odcinumberlist;
    l_grades university_api.t_grade_list;
    l_student varchar2(20):='CRUD_'||substr(rawtohex(sys_guid()),1,15);
    l_name varchar2(254); l_n number; l_term number;
    type t_names is table of varchar2(40) index by pls_integer;
    type t_snapshots is table of clob index by pls_integer;
    l_tables t_names; l_order t_names; l_before t_snapshots; l_after clob;
    procedure ok(p_test boolean,p_message varchar2) is
    begin
        if p_test is null or not p_test then raise_application_error(-20801,p_message); end if;
        l_checks:=l_checks+1;
        dbms_output.put_line('PASS: '||p_message);
    end;
    procedure snapshot_before is
    begin
        l_tables(1):='SPECIALTIES'; l_order(1):='specialty_id';
        l_tables(2):='ACADEMIC_TITLES'; l_order(2):='title_id';
        l_tables(3):='STUDY_YEARS'; l_order(3):='study_year_no';
        l_tables(4):='SEMESTERS'; l_order(4):='semester_no';
        l_tables(5):='GRADE_SCALE'; l_order(5):='grade_value';
        l_tables(6):='STUDENTS'; l_order(6):='faculty_number';
        l_tables(7):='TEACHERS'; l_order(7):='teacher_id';
        l_tables(8):='DISCIPLINES'; l_order(8):='discipline_id';
        l_tables(9):='DISCIPLINE_TEACHERS'; l_order(9):='curriculum_id,teacher_id,academic_year';
        l_tables(10):='GRADES'; l_order(10):='faculty_number,curriculum_id';
        l_tables(11):='CURRICULUM'; l_order(11):='curriculum_id';
        for i in 1..11 loop
            l_before(i):=dbms_xmlgen.getxml('select * from '||l_tables(i)||' order by '||l_order(i));
        end loop;
    end;
begin
    if user<>'UNIVERSITY_PROJECT' then raise_application_error(-20000,'Use UNIVERSITY_PROJECT.'); end if;
    savepoint crud_demo_start;
    lock table students,teachers,disciplines,discipline_teachers,grades,
        specialties,academic_titles,study_years,semesters,grade_scale,curriculum in exclusive mode nowait;
    snapshot_before;
    select min(specialty_id) into l_specialty from specialties;
    select min(title_id) into l_title from academic_titles;
    select min(study_year_no) into l_year from study_years;
    select min(semester_no) into l_sem from semesters;
    select min(teacher_id) into l_teacher from teachers;
    select discipline_id bulk collect into l_courses from
        (select discipline_id from disciplines order by discipline_id) where rownum<=3;
    if l_courses.count<3 or l_teacher is null then
        raise_application_error(-20802,'Load the supplied sample data first.');
    end if;

    -- SPECIALTIES: INSERT / SELECT / UPDATE / DELETE.
    specialty_ins('CRUD specialty',l_id);
    ok(sql%rowcount=1,'SPECIALTIES C');
    select specialty_name into l_name from specialties where specialty_id=l_id;
    ok(l_name='CRUD specialty','SPECIALTIES R');
    specialty_upd(l_id,'CRUD specialty updated');
    select specialty_name into l_name from specialties where specialty_id=l_id;
    ok(l_name='CRUD specialty updated','SPECIALTIES U');
    specialty_del(l_id);
    ok(sql%rowcount=1,'SPECIALTIES D');

    -- ACADEMIC_TITLES.
    academic_title_ins('CRUD title',l_id);
    ok(sql%rowcount=1,'ACADEMIC_TITLES C');
    select title_name into l_name from academic_titles where title_id=l_id;
    ok(l_name='CRUD title','ACADEMIC_TITLES R');
    academic_title_upd(l_id,'CRUD title updated');
    select title_name into l_name from academic_titles where title_id=l_id;
    ok(l_name='CRUD title updated','ACADEMIC_TITLES U');
    academic_title_del(l_id);
    ok(sql%rowcount=1,'ACADEMIC_TITLES D');

    -- STUDY_YEARS: use a free positive natural key.
    select max(study_year_no)+1 into l_id from study_years;
    study_year_ins(l_id,'CRUD year');
    ok(sql%rowcount=1,'STUDY_YEARS C');
    select year_label into l_name from study_years where study_year_no=l_id;
    ok(l_name='CRUD year','STUDY_YEARS R');
    study_year_upd(l_id,'CRUD year updated');
    select year_label into l_name from study_years where study_year_no=l_id;
    ok(l_name='CRUD year updated','STUDY_YEARS U');
    study_year_del(l_id);
    ok(sql%rowcount=1,'STUDY_YEARS D');

    -- SEMESTERS: an unused fixture year keeps the year/term formula valid.
    insert into study_years values(l_id,'CRUD semester fixture');
    l_n:=2*(l_id-1)+1;
    semester_ins(l_n,l_id,1);
    ok(sql%rowcount=1,'SEMESTERS C');
    select term_no into l_term from semesters where semester_no=l_n;
    ok(l_term=1,'SEMESTERS R');
    semester_upd(l_n,l_id,2,l_n+1);
    select term_no into l_term from semesters where semester_no=l_n+1;
    ok(l_term=2,'SEMESTERS U');
    semester_del(l_n+1);
    ok(sql%rowcount=1,'SEMESTERS D');
    study_year_del(l_id);

    -- GRADE_SCALE already contains all five legal values (2..6).
    -- In a savepoint, move references 6 -> 5, free 6, and demonstrate CRUD.
    -- Restore BOTH the original scale row and grades immediately afterwards.
    savepoint crud_scale_fixture;
    for g in (select g.faculty_number,c.discipline_id,g.grade_date from grades g join curriculum c on c.curriculum_id=g.curriculum_id where g.grade_value=6) loop
        university_api.set_grade(g.faculty_number,g.discipline_id,5,g.grade_date);
    end loop;
    grade_scale_del(6);
    grade_scale_ins(6,'CRUD excellent',1);
    ok(sql%rowcount=1,'GRADE_SCALE C');
    select grade_label into l_name from grade_scale where grade_value=6;
    ok(l_name='CRUD excellent','GRADE_SCALE R');
    grade_scale_upd(6,'CRUD excellent updated',1);
    select grade_label into l_name from grade_scale where grade_value=6;
    ok(l_name='CRUD excellent updated','GRADE_SCALE U');
    grade_scale_del(6);
    ok(sql%rowcount=1,'GRADE_SCALE D');
    rollback to crud_scale_fixture;

    -- TEACHERS: create a teacher with two existing courses, then remove him.
    teacher_curricula_ins('CRUD',null,'Teacher',l_title,'+359000009999','crud.teacher@university.example',
        sys.odcinumberlist(university_api.curriculum_for('00010001',l_courses(1)),university_api.curriculum_for('00010001',l_courses(2))),2025,l_id);
    select count(*) into l_n from teachers where teacher_id=l_id;
    ok(l_n=1,'TEACHERS C');
    select first_name into l_name from teachers where teacher_id=l_id;
    ok(l_name='CRUD','TEACHERS R');
    teacher_upd(l_id,'CRUD updated',null,'Teacher',l_title,
        '+359000009998','crud.teacher.updated@university.example');
    select first_name into l_name from teachers where teacher_id=l_id;
    ok(l_name='CRUD updated','TEACHERS U');
    teacher_del(l_id);
    select count(*) into l_n from teachers where teacher_id=l_id;
    ok(l_n=0,'TEACHERS D');

    -- DISCIPLINES: no enrolled students; teacher keeps his original courses.
    discipline_ins('CRUD discipline',l_sem,l_teacher,l_discipline,p_specialty=>1);
    select count(*) into l_n from disciplines where discipline_id=l_discipline;
    ok(l_n=1,'DISCIPLINES C');
    select discipline_name into l_name from disciplines where discipline_id=l_discipline;
    ok(l_name='CRUD discipline','DISCIPLINES R');
    discipline_upd(l_discipline,'CRUD discipline updated');
    select discipline_name into l_name from disciplines where discipline_id=l_discipline;
    ok(l_name='CRUD discipline updated','DISCIPLINES U');
    discipline_del(l_discipline);
    select count(*) into l_n from disciplines where discipline_id=l_discipline;
    ok(l_n=0,'DISCIPLINES D');

    -- STUDENTS: create together with two mandatory grades.
    l_grades(1).teacher_id:=1;l_grades(2).teacher_id:=1;
    l_grades(1).discipline_id:=l_courses(1); l_grades(1).grade_value:=5;
    l_grades(1).grade_date:=date '2026-10-13';
    l_grades(2).discipline_id:=l_courses(2); l_grades(2).grade_value:=6;
    l_grades(2).grade_date:=date '2026-10-13';
    student_ins(l_student,'CRUD',null,'Student',l_specialty,l_year,
        'crud.student@university.example',l_courses(1),5,date '2026-10-13',l_courses(2),6,date '2026-10-13',2025,1,1);
    select count(*) into l_n from students where faculty_number=l_student;
    ok(l_n=1,'STUDENTS C');
    select first_name into l_name from students where faculty_number=l_student;
    ok(l_name='CRUD','STUDENTS R');
    student_upd(l_student,'CRUD updated',null,'Student',l_specialty,l_year,
        'crud.student.updated@university.example');
    select first_name into l_name from students where faculty_number=l_student;
    ok(l_name='CRUD updated','STUDENTS U');

    -- GRADES: third grade can be deleted while the student retains two.
    grade_ins(l_student,l_courses(3),4,date '2026-10-13');
    select count(*) into l_n from grades where faculty_number=l_student and curriculum_id=university_api.curriculum_for(l_student,l_courses(3));
    ok(l_n=1,'GRADES C');
    select grade_value into l_n from grades where faculty_number=l_student and curriculum_id=university_api.curriculum_for(l_student,l_courses(3));
    ok(l_n=4,'GRADES R');
    grade_upd(l_student,l_courses(3),5,date '2026-10-14');
    select grade_value into l_n from grades where faculty_number=l_student and curriculum_id=university_api.curriculum_for(l_student,l_courses(3));
    ok(l_n=5,'GRADES U');
    grade_del(l_student,l_courses(3));
    select count(*) into l_n from grades where faculty_number=l_student and curriculum_id=university_api.curriculum_for(l_student,l_courses(3));
    ok(l_n=0,'GRADES D');
    student_del(l_student);
    select count(*) into l_n from students where faculty_number=l_student;
    ok(l_n=0,'STUDENTS D');

    -- DISCIPLINE_TEACHERS: create an extra assignment, update its teacher,
    -- then delete it. Every course always keeps its original teacher(s).
    teacher_curricula_ins('CRUD',null,'Assignment fixture',l_title,'+359000009997','crud.assignment@university.example',
        sys.odcinumberlist(university_api.curriculum_for('00010001',l_courses(1)),university_api.curriculum_for('00010001',l_courses(2))),2025,l_fixture_teacher);
    select min(teacher_id) into l_other from teachers t
    where t.teacher_id<>l_fixture_teacher and not exists
        (select 1 from discipline_teachers dt where dt.teacher_id=t.teacher_id and dt.curriculum_id=(select curriculum_id from curriculum where specialty_id=l_specialty and discipline_id=l_courses(3)));
    if l_other is null then raise_application_error(-20802,'No free co-teacher for this demonstration.'); end if;
    discipline_teacher_ins(university_api.curriculum_for('00010001',l_courses(3)),l_fixture_teacher,2025);
    select count(*) into l_n from discipline_teachers where curriculum_id=(select curriculum_id from curriculum where specialty_id=l_specialty and discipline_id=l_courses(3)) and teacher_id=l_fixture_teacher;
    ok(l_n=1,'DISCIPLINE_TEACHERS C');
    select teacher_id into l_n from discipline_teachers where curriculum_id=(select curriculum_id from curriculum where specialty_id=l_specialty and discipline_id=l_courses(3)) and teacher_id=l_fixture_teacher;
    ok(l_n=l_fixture_teacher,'DISCIPLINE_TEACHERS R');
    discipline_teacher_upd(university_api.curriculum_for('00010001',l_courses(3)),l_fixture_teacher,l_other,2025);
    select count(*) into l_n from discipline_teachers where curriculum_id=(select curriculum_id from curriculum where specialty_id=l_specialty and discipline_id=l_courses(3)) and teacher_id=l_other;
    ok(l_n=1,'DISCIPLINE_TEACHERS U');
    discipline_teacher_del(university_api.curriculum_for('00010001',l_courses(3)),l_other,2025);
    select count(*) into l_n from discipline_teachers where curriculum_id=(select curriculum_id from curriculum where specialty_id=l_specialty and discipline_id=l_courses(3)) and teacher_id=l_other;
    ok(l_n=0,'DISCIPLINE_TEACHERS D');
    teacher_del(l_fixture_teacher);


    -- CURRICULUM: a course may have different semesters in different specialties.
    insert into specialties(specialty_name) values('CRUD curriculum fixture') returning specialty_id into l_temp_specialty;
    curriculum_ins(l_temp_specialty,l_courses(1),1,l_teacher,l_curriculum);
    select count(*) into l_n from curriculum where curriculum_id=l_curriculum;
    ok(l_n=1,'CURRICULUM C');
    select semester_no into l_n from curriculum where curriculum_id=l_curriculum;
    ok(l_n=1,'CURRICULUM R');
    curriculum_upd(l_curriculum,2);
    select semester_no into l_n from curriculum where curriculum_id=l_curriculum;
    ok(l_n=2,'CURRICULUM U');
    curriculum_del(l_curriculum);
    select count(*) into l_n from curriculum where curriculum_id=l_curriculum;
    ok(l_n=0,'CURRICULUM D');
    delete from specialties where specialty_id=l_temp_specialty;

    university_api.validate_rules;
    ok(l_checks=44,'44 CRUD operations actually succeeded');
    rollback to crud_demo_start;
    for i in 1..11 loop
        l_after:=dbms_xmlgen.getxml('select * from '||l_tables(i)||' order by '||l_order(i));
        ok(dbms_lob.compare(l_before(i),l_after)=0,l_tables(i)||' all rows and fields restored');
        dbms_lob.freetemporary(l_before(i)); dbms_lob.freetemporary(l_after);
    end loop;
    dbms_output.put_line('STANDALONE_CRUD_VALIDATION_PASSED: 44 operations; 11 tables; 56 checks; own changes rolled back');
exception when others then
    rollback to crud_demo_start;
    raise;
end;
/


declare n number;l_label study_years.year_label%type;
begin
 select count(*) into n from study_years where study_year_no=1 and year_label='TX_CHECK_37';
 if n<>1 then raise_application_error(-20398,'Demo lost earlier pending work: 38_standalone_crud_validation.sql/success');end if;
 dbms_output.put_line('TX_PASS|38_standalone_crud_validation.sql|success|earlier_pending_work_kept');
 rollback to transaction_case_start;
 select year_label into l_label from study_years where study_year_no=1;
 if l_label<>:tx_previous_label then raise_application_error(-20398,'Demo committed the caller transaction: 38_standalone_crud_validation.sql/success');end if;
 dbms_output.put_line('TX_PASS|38_standalone_crud_validation.sql|success|not_committed_and_restored');
exception when others then rollback to transaction_suite_start;raise;
end;
/


prompt TRANSACTION_CASE|38_standalone_crud_validation.sql|injected_failure
savepoint transaction_case_start;
begin
 select year_label into :tx_previous_label from study_years where study_year_no=1;
 update study_years set year_label='TX_CHECK_38' where study_year_no=1;
end;
/

-- Stored procedure CRUD: C=INSERT, R=SELECT, U=UPDATE, D=DELETE: one actual operation of each kind
-- for all eleven tables. Protected tables are changed through UNIVERSITY_API.
-- Run with F5 in SQL Developer after installing the current 02_programs.sql.
-- No COMMIT or DDL. Own changes are rolled back; caller's earlier work is kept.
-- Sequences advance normally even when table changes are rolled back.
set define off
set serveroutput on size unlimited
whenever sqlerror continue none

declare
    l_checks pls_integer:=0;
    l_id number; l_year number; l_sem number; l_title number; l_specialty number;
    l_teacher number; l_other number; l_fixture_teacher number; l_discipline number; l_curriculum number; l_temp_specialty number;
    l_courses sys.odcinumberlist;
    l_grades university_api.t_grade_list;
    l_student varchar2(20):='CRUD_'||substr(rawtohex(sys_guid()),1,15);
    l_name varchar2(254); l_n number; l_term number;
    type t_names is table of varchar2(40) index by pls_integer;
    type t_snapshots is table of clob index by pls_integer;
    l_tables t_names; l_order t_names; l_before t_snapshots; l_after clob;
    procedure ok(p_test boolean,p_message varchar2) is
    begin
        if p_test is null or not p_test then raise_application_error(-20801,p_message); end if;
        l_checks:=l_checks+1;
        dbms_output.put_line('PASS: '||p_message);
    end;
    procedure snapshot_before is
    begin
        l_tables(1):='SPECIALTIES'; l_order(1):='specialty_id';
        l_tables(2):='ACADEMIC_TITLES'; l_order(2):='title_id';
        l_tables(3):='STUDY_YEARS'; l_order(3):='study_year_no';
        l_tables(4):='SEMESTERS'; l_order(4):='semester_no';
        l_tables(5):='GRADE_SCALE'; l_order(5):='grade_value';
        l_tables(6):='STUDENTS'; l_order(6):='faculty_number';
        l_tables(7):='TEACHERS'; l_order(7):='teacher_id';
        l_tables(8):='DISCIPLINES'; l_order(8):='discipline_id';
        l_tables(9):='DISCIPLINE_TEACHERS'; l_order(9):='curriculum_id,teacher_id,academic_year';
        l_tables(10):='GRADES'; l_order(10):='faculty_number,curriculum_id';
        l_tables(11):='CURRICULUM'; l_order(11):='curriculum_id';
        for i in 1..11 loop
            l_before(i):=dbms_xmlgen.getxml('select * from '||l_tables(i)||' order by '||l_order(i));
        end loop;
    end;
begin
    if user<>'UNIVERSITY_PROJECT' then raise_application_error(-20000,'Use UNIVERSITY_PROJECT.'); end if;
    savepoint crud_demo_start;
 raise_application_error(-20399,'Injected demo failure');

    lock table students,teachers,disciplines,discipline_teachers,grades,
        specialties,academic_titles,study_years,semesters,grade_scale,curriculum in exclusive mode nowait;
    snapshot_before;
    select min(specialty_id) into l_specialty from specialties;
    select min(title_id) into l_title from academic_titles;
    select min(study_year_no) into l_year from study_years;
    select min(semester_no) into l_sem from semesters;
    select min(teacher_id) into l_teacher from teachers;
    select discipline_id bulk collect into l_courses from
        (select discipline_id from disciplines order by discipline_id) where rownum<=3;
    if l_courses.count<3 or l_teacher is null then
        raise_application_error(-20802,'Load the supplied sample data first.');
    end if;

    -- SPECIALTIES: INSERT / SELECT / UPDATE / DELETE.
    specialty_ins('CRUD specialty',l_id);
    ok(sql%rowcount=1,'SPECIALTIES C');
    select specialty_name into l_name from specialties where specialty_id=l_id;
    ok(l_name='CRUD specialty','SPECIALTIES R');
    specialty_upd(l_id,'CRUD specialty updated');
    select specialty_name into l_name from specialties where specialty_id=l_id;
    ok(l_name='CRUD specialty updated','SPECIALTIES U');
    specialty_del(l_id);
    ok(sql%rowcount=1,'SPECIALTIES D');

    -- ACADEMIC_TITLES.
    academic_title_ins('CRUD title',l_id);
    ok(sql%rowcount=1,'ACADEMIC_TITLES C');
    select title_name into l_name from academic_titles where title_id=l_id;
    ok(l_name='CRUD title','ACADEMIC_TITLES R');
    academic_title_upd(l_id,'CRUD title updated');
    select title_name into l_name from academic_titles where title_id=l_id;
    ok(l_name='CRUD title updated','ACADEMIC_TITLES U');
    academic_title_del(l_id);
    ok(sql%rowcount=1,'ACADEMIC_TITLES D');

    -- STUDY_YEARS: use a free positive natural key.
    select max(study_year_no)+1 into l_id from study_years;
    study_year_ins(l_id,'CRUD year');
    ok(sql%rowcount=1,'STUDY_YEARS C');
    select year_label into l_name from study_years where study_year_no=l_id;
    ok(l_name='CRUD year','STUDY_YEARS R');
    study_year_upd(l_id,'CRUD year updated');
    select year_label into l_name from study_years where study_year_no=l_id;
    ok(l_name='CRUD year updated','STUDY_YEARS U');
    study_year_del(l_id);
    ok(sql%rowcount=1,'STUDY_YEARS D');

    -- SEMESTERS: an unused fixture year keeps the year/term formula valid.
    insert into study_years values(l_id,'CRUD semester fixture');
    l_n:=2*(l_id-1)+1;
    semester_ins(l_n,l_id,1);
    ok(sql%rowcount=1,'SEMESTERS C');
    select term_no into l_term from semesters where semester_no=l_n;
    ok(l_term=1,'SEMESTERS R');
    semester_upd(l_n,l_id,2,l_n+1);
    select term_no into l_term from semesters where semester_no=l_n+1;
    ok(l_term=2,'SEMESTERS U');
    semester_del(l_n+1);
    ok(sql%rowcount=1,'SEMESTERS D');
    study_year_del(l_id);

    -- GRADE_SCALE already contains all five legal values (2..6).
    -- In a savepoint, move references 6 -> 5, free 6, and demonstrate CRUD.
    -- Restore BOTH the original scale row and grades immediately afterwards.
    savepoint crud_scale_fixture;
    for g in (select g.faculty_number,c.discipline_id,g.grade_date from grades g join curriculum c on c.curriculum_id=g.curriculum_id where g.grade_value=6) loop
        university_api.set_grade(g.faculty_number,g.discipline_id,5,g.grade_date);
    end loop;
    grade_scale_del(6);
    grade_scale_ins(6,'CRUD excellent',1);
    ok(sql%rowcount=1,'GRADE_SCALE C');
    select grade_label into l_name from grade_scale where grade_value=6;
    ok(l_name='CRUD excellent','GRADE_SCALE R');
    grade_scale_upd(6,'CRUD excellent updated',1);
    select grade_label into l_name from grade_scale where grade_value=6;
    ok(l_name='CRUD excellent updated','GRADE_SCALE U');
    grade_scale_del(6);
    ok(sql%rowcount=1,'GRADE_SCALE D');
    rollback to crud_scale_fixture;

    -- TEACHERS: create a teacher with two existing courses, then remove him.
    teacher_curricula_ins('CRUD',null,'Teacher',l_title,'+359000009999','crud.teacher@university.example',
        sys.odcinumberlist(university_api.curriculum_for('00010001',l_courses(1)),university_api.curriculum_for('00010001',l_courses(2))),2025,l_id);
    select count(*) into l_n from teachers where teacher_id=l_id;
    ok(l_n=1,'TEACHERS C');
    select first_name into l_name from teachers where teacher_id=l_id;
    ok(l_name='CRUD','TEACHERS R');
    teacher_upd(l_id,'CRUD updated',null,'Teacher',l_title,
        '+359000009998','crud.teacher.updated@university.example');
    select first_name into l_name from teachers where teacher_id=l_id;
    ok(l_name='CRUD updated','TEACHERS U');
    teacher_del(l_id);
    select count(*) into l_n from teachers where teacher_id=l_id;
    ok(l_n=0,'TEACHERS D');

    -- DISCIPLINES: no enrolled students; teacher keeps his original courses.
    discipline_ins('CRUD discipline',l_sem,l_teacher,l_discipline,p_specialty=>1);
    select count(*) into l_n from disciplines where discipline_id=l_discipline;
    ok(l_n=1,'DISCIPLINES C');
    select discipline_name into l_name from disciplines where discipline_id=l_discipline;
    ok(l_name='CRUD discipline','DISCIPLINES R');
    discipline_upd(l_discipline,'CRUD discipline updated');
    select discipline_name into l_name from disciplines where discipline_id=l_discipline;
    ok(l_name='CRUD discipline updated','DISCIPLINES U');
    discipline_del(l_discipline);
    select count(*) into l_n from disciplines where discipline_id=l_discipline;
    ok(l_n=0,'DISCIPLINES D');

    -- STUDENTS: create together with two mandatory grades.
    l_grades(1).teacher_id:=1;l_grades(2).teacher_id:=1;
    l_grades(1).discipline_id:=l_courses(1); l_grades(1).grade_value:=5;
    l_grades(1).grade_date:=date '2026-10-13';
    l_grades(2).discipline_id:=l_courses(2); l_grades(2).grade_value:=6;
    l_grades(2).grade_date:=date '2026-10-13';
    student_ins(l_student,'CRUD',null,'Student',l_specialty,l_year,
        'crud.student@university.example',l_courses(1),5,date '2026-10-13',l_courses(2),6,date '2026-10-13',2025,1,1);
    select count(*) into l_n from students where faculty_number=l_student;
    ok(l_n=1,'STUDENTS C');
    select first_name into l_name from students where faculty_number=l_student;
    ok(l_name='CRUD','STUDENTS R');
    student_upd(l_student,'CRUD updated',null,'Student',l_specialty,l_year,
        'crud.student.updated@university.example');
    select first_name into l_name from students where faculty_number=l_student;
    ok(l_name='CRUD updated','STUDENTS U');

    -- GRADES: third grade can be deleted while the student retains two.
    grade_ins(l_student,l_courses(3),4,date '2026-10-13');
    select count(*) into l_n from grades where faculty_number=l_student and curriculum_id=university_api.curriculum_for(l_student,l_courses(3));
    ok(l_n=1,'GRADES C');
    select grade_value into l_n from grades where faculty_number=l_student and curriculum_id=university_api.curriculum_for(l_student,l_courses(3));
    ok(l_n=4,'GRADES R');
    grade_upd(l_student,l_courses(3),5,date '2026-10-14');
    select grade_value into l_n from grades where faculty_number=l_student and curriculum_id=university_api.curriculum_for(l_student,l_courses(3));
    ok(l_n=5,'GRADES U');
    grade_del(l_student,l_courses(3));
    select count(*) into l_n from grades where faculty_number=l_student and curriculum_id=university_api.curriculum_for(l_student,l_courses(3));
    ok(l_n=0,'GRADES D');
    student_del(l_student);
    select count(*) into l_n from students where faculty_number=l_student;
    ok(l_n=0,'STUDENTS D');

    -- DISCIPLINE_TEACHERS: create an extra assignment, update its teacher,
    -- then delete it. Every course always keeps its original teacher(s).
    teacher_curricula_ins('CRUD',null,'Assignment fixture',l_title,'+359000009997','crud.assignment@university.example',
        sys.odcinumberlist(university_api.curriculum_for('00010001',l_courses(1)),university_api.curriculum_for('00010001',l_courses(2))),2025,l_fixture_teacher);
    select min(teacher_id) into l_other from teachers t
    where t.teacher_id<>l_fixture_teacher and not exists
        (select 1 from discipline_teachers dt where dt.teacher_id=t.teacher_id and dt.curriculum_id=(select curriculum_id from curriculum where specialty_id=l_specialty and discipline_id=l_courses(3)));
    if l_other is null then raise_application_error(-20802,'No free co-teacher for this demonstration.'); end if;
    discipline_teacher_ins(university_api.curriculum_for('00010001',l_courses(3)),l_fixture_teacher,2025);
    select count(*) into l_n from discipline_teachers where curriculum_id=(select curriculum_id from curriculum where specialty_id=l_specialty and discipline_id=l_courses(3)) and teacher_id=l_fixture_teacher;
    ok(l_n=1,'DISCIPLINE_TEACHERS C');
    select teacher_id into l_n from discipline_teachers where curriculum_id=(select curriculum_id from curriculum where specialty_id=l_specialty and discipline_id=l_courses(3)) and teacher_id=l_fixture_teacher;
    ok(l_n=l_fixture_teacher,'DISCIPLINE_TEACHERS R');
    discipline_teacher_upd(university_api.curriculum_for('00010001',l_courses(3)),l_fixture_teacher,l_other,2025);
    select count(*) into l_n from discipline_teachers where curriculum_id=(select curriculum_id from curriculum where specialty_id=l_specialty and discipline_id=l_courses(3)) and teacher_id=l_other;
    ok(l_n=1,'DISCIPLINE_TEACHERS U');
    discipline_teacher_del(university_api.curriculum_for('00010001',l_courses(3)),l_other,2025);
    select count(*) into l_n from discipline_teachers where curriculum_id=(select curriculum_id from curriculum where specialty_id=l_specialty and discipline_id=l_courses(3)) and teacher_id=l_other;
    ok(l_n=0,'DISCIPLINE_TEACHERS D');
    teacher_del(l_fixture_teacher);


    -- CURRICULUM: a course may have different semesters in different specialties.
    insert into specialties(specialty_name) values('CRUD curriculum fixture') returning specialty_id into l_temp_specialty;
    curriculum_ins(l_temp_specialty,l_courses(1),1,l_teacher,l_curriculum);
    select count(*) into l_n from curriculum where curriculum_id=l_curriculum;
    ok(l_n=1,'CURRICULUM C');
    select semester_no into l_n from curriculum where curriculum_id=l_curriculum;
    ok(l_n=1,'CURRICULUM R');
    curriculum_upd(l_curriculum,2);
    select semester_no into l_n from curriculum where curriculum_id=l_curriculum;
    ok(l_n=2,'CURRICULUM U');
    curriculum_del(l_curriculum);
    select count(*) into l_n from curriculum where curriculum_id=l_curriculum;
    ok(l_n=0,'CURRICULUM D');
    delete from specialties where specialty_id=l_temp_specialty;

    university_api.validate_rules;
    ok(l_checks=44,'44 CRUD operations actually succeeded');
    rollback to crud_demo_start;
    for i in 1..11 loop
        l_after:=dbms_xmlgen.getxml('select * from '||l_tables(i)||' order by '||l_order(i));
        ok(dbms_lob.compare(l_before(i),l_after)=0,l_tables(i)||' all rows and fields restored');
        dbms_lob.freetemporary(l_before(i)); dbms_lob.freetemporary(l_after);
    end loop;
    dbms_output.put_line('STANDALONE_CRUD_VALIDATION_PASSED: 44 operations; 11 tables; 56 checks; own changes rolled back');
exception when others then
    rollback to crud_demo_start;
    raise;
end;
/


declare n number;l_label study_years.year_label%type;
begin
 select count(*) into n from study_years where study_year_no=1 and year_label='TX_CHECK_38';
 if n<>1 then raise_application_error(-20398,'Demo lost earlier pending work: 38_standalone_crud_validation.sql/injected_failure');end if;
 dbms_output.put_line('TX_PASS|38_standalone_crud_validation.sql|injected_failure|earlier_pending_work_kept');
 rollback to transaction_case_start;
 select year_label into l_label from study_years where study_year_no=1;
 if l_label<>:tx_previous_label then raise_application_error(-20398,'Demo committed the caller transaction: 38_standalone_crud_validation.sql/injected_failure');end if;
 dbms_output.put_line('TX_PASS|38_standalone_crud_validation.sql|injected_failure|not_committed_and_restored');
exception when others then rollback to transaction_suite_start;raise;
end;
/


prompt TRANSACTION_CASE|39_standalone_crud_demo.sql|success
savepoint transaction_case_start;
begin
 select year_label into :tx_previous_label from study_years where study_year_no=1;
 update study_years set year_label='TX_CHECK_39' where study_year_no=1;
end;
/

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


declare n number;l_label study_years.year_label%type;
begin
 select count(*) into n from study_years where study_year_no=1 and year_label='TX_CHECK_39';
 if n<>1 then raise_application_error(-20398,'Demo lost earlier pending work: 39_standalone_crud_demo.sql/success');end if;
 dbms_output.put_line('TX_PASS|39_standalone_crud_demo.sql|success|earlier_pending_work_kept');
 rollback to transaction_case_start;
 select year_label into l_label from study_years where study_year_no=1;
 if l_label<>:tx_previous_label then raise_application_error(-20398,'Demo committed the caller transaction: 39_standalone_crud_demo.sql/success');end if;
 dbms_output.put_line('TX_PASS|39_standalone_crud_demo.sql|success|not_committed_and_restored');
exception when others then rollback to transaction_suite_start;raise;
end;
/


prompt TRANSACTION_CASE|39_standalone_crud_demo.sql|injected_failure
savepoint transaction_case_start;
begin
 select year_label into :tx_previous_label from study_years where study_year_no=1;
 update study_years set year_label='TX_CHECK_40' where study_year_no=1;
end;
/

-- F5 as UNIVERSITY_PROJECT. No DDL, COMMIT or global ROLLBACK.
set define off
set serveroutput on size unlimited
whenever sqlerror continue none
declare sp number;title_key number;year_no number;sem number;
begin
 savepoint standalone_demo;
 raise_application_error(-20399,'Injected demo failure');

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


declare n number;l_label study_years.year_label%type;
begin
 select count(*) into n from study_years where study_year_no=1 and year_label='TX_CHECK_40';
 if n<>1 then raise_application_error(-20398,'Demo lost earlier pending work: 39_standalone_crud_demo.sql/injected_failure');end if;
 dbms_output.put_line('TX_PASS|39_standalone_crud_demo.sql|injected_failure|earlier_pending_work_kept');
 rollback to transaction_case_start;
 select year_label into l_label from study_years where study_year_no=1;
 if l_label<>:tx_previous_label then raise_application_error(-20398,'Demo committed the caller transaction: 39_standalone_crud_demo.sql/injected_failure');end if;
 dbms_output.put_line('TX_PASS|39_standalone_crud_demo.sql|injected_failure|not_committed_and_restored');
exception when others then rollback to transaction_suite_start;raise;
end;
/


prompt TRANSACTION_CASE|40_completion_validation.sql|success
savepoint transaction_case_start;
begin
 select year_label into :tx_previous_label from study_years where study_year_no=1;
 update study_years set year_label='TX_CHECK_41' where study_year_no=1;
end;
/

-- Public regression tests for the completed stored API and reporting contract.
-- No DDL or COMMIT. Preserve all earlier work in this session.
set define off
set serveroutput on size unlimited
whenever sqlerror continue none
declare
 checks number:=0;n number;c1 number;c2 number;c_same number;t number;key_value number;
 before_g clob;before_dt clob;rc sys_refcursor;cur integer;cols dbms_sql.desc_tab2;cnt integer;seen number;
 str_value varchar2(4000);num_value number;date_value date;lob_value clob;author number;
 procedure ok(b boolean,msg varchar2) is
 begin
  if b is null or not b then raise_application_error(-20390,msg);end if;
  checks:=checks+1;dbms_output.put_line('PASS: '||msg);
 end;
 procedure rejects(stmt varchar2,wanted number,msg varchar2) is actual number:=0;
 begin
  begin execute immediate stmt;exception when others then actual:=sqlcode;end;
  ok(actual=wanted,msg||' (expected '||wanted||', actual '||actual||')');
 end;
begin
 savepoint completion_validation;
 before_g:=dbms_xmlgen.getxml('select * from grades order by faculty_number,curriculum_id');
 before_dt:=dbms_xmlgen.getxml('select * from discipline_teachers order by curriculum_id,teacher_id,academic_year');
 select count(*) into n from user_objects where object_type='PROCEDURE' and status='VALID';ok(n=49,'49 standalone procedure objects are valid');
 select count(*) into n from user_procedures where object_name in('SPECIALTY_INS','SPECIALTY_UPD','SPECIALTY_DEL','ACADEMIC_TITLE_INS','ACADEMIC_TITLE_UPD','ACADEMIC_TITLE_DEL','STUDY_YEAR_INS','STUDY_YEAR_UPD','STUDY_YEAR_DEL','SEMESTER_INS','SEMESTER_UPD','SEMESTER_DEL','GRADE_SCALE_INS','GRADE_SCALE_UPD','GRADE_SCALE_DEL');ok(n=15,'All 15 reference C/U/D procedure objects exist');
 select count(*) into n from user_triggers where status='ENABLED';ok(n=12,'All 12 existing triggers remain enabled');
 select count(*) into n from user_sequences;ok(n=5,'Five surrogate-key sequences; no fake sequence for natural/composite keys');
 select count(*) into n from user_objects where status<>'VALID';ok(n=0,'No invalid schema objects');
 select count(*) into n from user_constraints where status<>'ENABLED' or validated<>'VALIDATED';ok(n=0,'All constraints remain enabled and validated');
 rejects('begin specialty_upd(-1,''missing'');end;',-20080,'Specialty UPDATE rejects a missing row');
 rejects('begin specialty_del(-1);end;',-20080,'Specialty DELETE rejects a missing row');
 rejects('begin academic_title_upd(-1,''missing'');end;',-20080,'Title UPDATE rejects a missing row');
 rejects('begin academic_title_del(-1);end;',-20080,'Title DELETE rejects a missing row');
 rejects('begin study_year_upd(-1,''missing'');end;',-20080,'Study-year UPDATE rejects a missing row');
 rejects('begin study_year_del(-1);end;',-20080,'Study-year DELETE rejects a missing row');
 rejects('begin semester_upd(-1,1,1);end;',-20080,'Semester UPDATE rejects a missing row');
 rejects('begin semester_del(-1);end;',-20080,'Semester DELETE rejects a missing row');
 rejects('begin grade_scale_upd(-1,''missing'',1);end;',-20080,'Grade-scale UPDATE rejects a missing row');
 rejects('begin grade_scale_del(-1);end;',-20080,'Grade-scale DELETE rejects a missing row');
 rejects('begin specialty_del(1);end;',-2292,'Referenced specialty cannot be deleted');
 rejects('begin academic_title_del(1);end;',-2292,'Referenced title cannot be deleted');
 rejects('begin study_year_del(1);end;',-2292,'Referenced study year cannot be deleted');
 rejects('begin semester_del(1);end;',-2292,'Referenced semester cannot be deleted');
 rejects('begin grade_scale_del(6);end;',-2292,'Referenced grade value cannot be deleted');
 rejects('begin grade_scale_ins(2.5,''bad'',0);end;',-2290,'Reference procedure rejects a fractional grade value');
 rejects('begin grade_scale_upd(2,''bad'',1);end;',-2290,'Passing flag must agree with the grade value');
 rejects('begin semester_ins(999,1,1);end;',-2290,'Semester procedure enforces year/term formula');
 rejects('begin study_year_ins(1.5,''bad'');end;',-2290,'Study year must be an integer');
 rejects('declare x number;begin specialty_ins(''   '',x);end;',-2290,'Blank specialty is rejected');
 specialty_ins('COMPLETION auto key',key_value);ok(key_value>0,'Specialty BEFORE INSERT assigns a key through its standalone procedure');
 rejects('declare x number;begin specialty_ins(''COMPLETION auto key'',x);end;',-1,'Duplicate specialty name is rejected');
 specialty_del(key_value);
 academic_title_ins('COMPLETION auto title',key_value);ok(key_value>0,'Title BEFORE INSERT assigns a key through its standalone procedure');
 academic_title_del(key_value);
 c1:=university_api.curriculum_for('00010001',1);c2:=university_api.curriculum_for('00010001',2);
 select curriculum_id into c_same from curriculum where specialty_id=2 and discipline_id=1;
 rejects('begin university_api.assign_teacher(1,6,2025);end;',-20173,'Catalogue-only helper rejects ambiguous specialty');
 rejects('declare x number;begin discipline_ins(''ambiguous'',1,1,x,2025);end;',-20173,'Creating a curriculum requires an explicit specialty');
 rejects('begin grade_ins(''00010007'',1,4,date ''2026-06-15'',2025);end;',-20174,'New grade requires an explicit author when co-teachers exist');
 rejects('begin grade_ins(''00010007'',1,4,date ''2026-06-15'',2025,3);end;',-2291,'Composite FK still rejects an unassigned author for a new grade');
 rejects('begin grade_upd(''00010001'',1,4,date ''2026-06-15'',2025,2);end;',-20176,'Owner API also refuses to transfer an existing grade to a co-teacher');
 rejects('begin university_api.assign_curriculum_teacher('||c1||',6,2031);end;',-20175,'Single first course in a new year is rejected');
 rejects('begin university_api.assign_teacher_year(6,2031,sys.odcinumberlist('||c1||','||c_same||'));end;',-20175,'Same catalogue discipline in two specialties counts only once per year');
 university_api.assign_teacher_year(6,2031,sys.odcinumberlist(c1,c2));
 select count(distinct c.discipline_id) into n from discipline_teachers dt join curriculum c on c.curriculum_id=dt.curriculum_id where dt.teacher_id=6 and dt.academic_year=2031;
 ok(n=2,'Atomic year assignment accepts two different catalogue disciplines');
 rejects('begin university_api.unassign_curriculum_teacher('||c1||',6,2031);end;',-20175,'Cannot leave one discipline in an active teacher-year');
 university_api.unassign_teacher_year(6,2031);
 select count(*) into n from discipline_teachers where teacher_id=6 and academic_year=2031;ok(n=0,'Unused teacher-year can be removed as one bundle');
 select count(*) into n from discipline_teachers where teacher_id=6 and academic_year=2025;ok(n>0,'Year bundle never removes historical appointments');
 select count(*) into n from(select dt.teacher_id,dt.academic_year from discipline_teachers dt join curriculum c on c.curriculum_id=dt.curriculum_id group by dt.teacher_id,dt.academic_year having count(distinct c.discipline_id)<2);ok(n=0,'Every stored active teacher-year satisfies the new minimum');
 select count(*) into n from discipline_teachers;ok(n=54,'Exactly one approved fictional appointment added to the previous 53');
 select count(*) into n from grades;ok(n=64,'All 64 grades retained');
 select teacher_id into author from grades where faculty_number='00010001' and curriculum_id=c1;
 grade_upd('00010001',1,5,date '2026-06-15');
 select teacher_id into t from grades where faculty_number='00010001' and curriculum_id=c1;ok(t=author,'Administrator omission preserves the existing grading author');
 university_api.get_academic_report('00010001',rc);
 cur:=dbms_sql.to_cursor_number(rc);dbms_sql.describe_columns2(cur,cnt,cols);
 ok(cnt=24,'Academic REF CURSOR has 24 explicit presentation columns');
 n:=0;
 for i in 1..cnt loop
  if regexp_like(cols(i).col_name,'(^|_)ID$','i') then raise_application_error(-20390,'Surrogate ID leaked into REF CURSOR');end if;
  if cols(i).col_name='FACULTY_NUMBER' then n:=n+1;end if;
  case cols(i).col_type
   when 1 then dbms_sql.define_column(cur,i,str_value,4000);
   when 2 then dbms_sql.define_column(cur,i,num_value);
   when 12 then dbms_sql.define_column(cur,i,date_value);
   when 112 then dbms_sql.define_column(cur,i,lob_value);
   else raise_application_error(-20390,'Unexpected cursor type');
  end case;
 end loop;
 ok(n=1,'Surrogate IDs hidden; faculty number retained as an allowed natural identifier');
 seen:=0;while dbms_sql.fetch_rows(cur)>0 loop seen:=seen+1;end loop;
 dbms_sql.close_cursor(cur);cur:=null;
 ok(seen=4,'REF CURSOR still returns exactly the four student grades');
 rollback to completion_validation;
 ok(dbms_lob.compare(before_g,dbms_xmlgen.getxml('select * from grades order by faculty_number,curriculum_id'))=0,'All grade rows, dates and authors restored');
 ok(dbms_lob.compare(before_dt,dbms_xmlgen.getxml('select * from discipline_teachers order by curriculum_id,teacher_id,academic_year'))=0,'All appointment rows restored');
 ok(not university_api.write_allowed,'Write guard closed after successes and failures');
 dbms_output.put_line('COMPLETION_VALIDATION_PASSED: '||checks||' checks');
exception when others then
 if cur is not null and dbms_sql.is_open(cur) then dbms_sql.close_cursor(cur);end if;
 rollback to completion_validation;raise;
end;
/


declare n number;l_label study_years.year_label%type;
begin
 select count(*) into n from study_years where study_year_no=1 and year_label='TX_CHECK_41';
 if n<>1 then raise_application_error(-20398,'Demo lost earlier pending work: 40_completion_validation.sql/success');end if;
 dbms_output.put_line('TX_PASS|40_completion_validation.sql|success|earlier_pending_work_kept');
 rollback to transaction_case_start;
 select year_label into l_label from study_years where study_year_no=1;
 if l_label<>:tx_previous_label then raise_application_error(-20398,'Demo committed the caller transaction: 40_completion_validation.sql/success');end if;
 dbms_output.put_line('TX_PASS|40_completion_validation.sql|success|not_committed_and_restored');
exception when others then rollback to transaction_suite_start;raise;
end;
/


prompt TRANSACTION_CASE|40_completion_validation.sql|injected_failure
savepoint transaction_case_start;
begin
 select year_label into :tx_previous_label from study_years where study_year_no=1;
 update study_years set year_label='TX_CHECK_42' where study_year_no=1;
end;
/

-- Public regression tests for the completed stored API and reporting contract.
-- No DDL or COMMIT. Preserve all earlier work in this session.
set define off
set serveroutput on size unlimited
whenever sqlerror continue none
declare
 checks number:=0;n number;c1 number;c2 number;c_same number;t number;key_value number;
 before_g clob;before_dt clob;rc sys_refcursor;cur integer;cols dbms_sql.desc_tab2;cnt integer;seen number;
 str_value varchar2(4000);num_value number;date_value date;lob_value clob;author number;
 procedure ok(b boolean,msg varchar2) is
 begin
  if b is null or not b then raise_application_error(-20390,msg);end if;
  checks:=checks+1;dbms_output.put_line('PASS: '||msg);
 end;
 procedure rejects(stmt varchar2,wanted number,msg varchar2) is actual number:=0;
 begin
  begin execute immediate stmt;exception when others then actual:=sqlcode;end;
  ok(actual=wanted,msg||' (expected '||wanted||', actual '||actual||')');
 end;
begin
 savepoint completion_validation;
 raise_application_error(-20399,'Injected demo failure');

 before_g:=dbms_xmlgen.getxml('select * from grades order by faculty_number,curriculum_id');
 before_dt:=dbms_xmlgen.getxml('select * from discipline_teachers order by curriculum_id,teacher_id,academic_year');
 select count(*) into n from user_objects where object_type='PROCEDURE' and status='VALID';ok(n=49,'49 standalone procedure objects are valid');
 select count(*) into n from user_procedures where object_name in('SPECIALTY_INS','SPECIALTY_UPD','SPECIALTY_DEL','ACADEMIC_TITLE_INS','ACADEMIC_TITLE_UPD','ACADEMIC_TITLE_DEL','STUDY_YEAR_INS','STUDY_YEAR_UPD','STUDY_YEAR_DEL','SEMESTER_INS','SEMESTER_UPD','SEMESTER_DEL','GRADE_SCALE_INS','GRADE_SCALE_UPD','GRADE_SCALE_DEL');ok(n=15,'All 15 reference C/U/D procedure objects exist');
 select count(*) into n from user_triggers where status='ENABLED';ok(n=12,'All 12 existing triggers remain enabled');
 select count(*) into n from user_sequences;ok(n=5,'Five surrogate-key sequences; no fake sequence for natural/composite keys');
 select count(*) into n from user_objects where status<>'VALID';ok(n=0,'No invalid schema objects');
 select count(*) into n from user_constraints where status<>'ENABLED' or validated<>'VALIDATED';ok(n=0,'All constraints remain enabled and validated');
 rejects('begin specialty_upd(-1,''missing'');end;',-20080,'Specialty UPDATE rejects a missing row');
 rejects('begin specialty_del(-1);end;',-20080,'Specialty DELETE rejects a missing row');
 rejects('begin academic_title_upd(-1,''missing'');end;',-20080,'Title UPDATE rejects a missing row');
 rejects('begin academic_title_del(-1);end;',-20080,'Title DELETE rejects a missing row');
 rejects('begin study_year_upd(-1,''missing'');end;',-20080,'Study-year UPDATE rejects a missing row');
 rejects('begin study_year_del(-1);end;',-20080,'Study-year DELETE rejects a missing row');
 rejects('begin semester_upd(-1,1,1);end;',-20080,'Semester UPDATE rejects a missing row');
 rejects('begin semester_del(-1);end;',-20080,'Semester DELETE rejects a missing row');
 rejects('begin grade_scale_upd(-1,''missing'',1);end;',-20080,'Grade-scale UPDATE rejects a missing row');
 rejects('begin grade_scale_del(-1);end;',-20080,'Grade-scale DELETE rejects a missing row');
 rejects('begin specialty_del(1);end;',-2292,'Referenced specialty cannot be deleted');
 rejects('begin academic_title_del(1);end;',-2292,'Referenced title cannot be deleted');
 rejects('begin study_year_del(1);end;',-2292,'Referenced study year cannot be deleted');
 rejects('begin semester_del(1);end;',-2292,'Referenced semester cannot be deleted');
 rejects('begin grade_scale_del(6);end;',-2292,'Referenced grade value cannot be deleted');
 rejects('begin grade_scale_ins(2.5,''bad'',0);end;',-2290,'Reference procedure rejects a fractional grade value');
 rejects('begin grade_scale_upd(2,''bad'',1);end;',-2290,'Passing flag must agree with the grade value');
 rejects('begin semester_ins(999,1,1);end;',-2290,'Semester procedure enforces year/term formula');
 rejects('begin study_year_ins(1.5,''bad'');end;',-2290,'Study year must be an integer');
 rejects('declare x number;begin specialty_ins(''   '',x);end;',-2290,'Blank specialty is rejected');
 specialty_ins('COMPLETION auto key',key_value);ok(key_value>0,'Specialty BEFORE INSERT assigns a key through its standalone procedure');
 rejects('declare x number;begin specialty_ins(''COMPLETION auto key'',x);end;',-1,'Duplicate specialty name is rejected');
 specialty_del(key_value);
 academic_title_ins('COMPLETION auto title',key_value);ok(key_value>0,'Title BEFORE INSERT assigns a key through its standalone procedure');
 academic_title_del(key_value);
 c1:=university_api.curriculum_for('00010001',1);c2:=university_api.curriculum_for('00010001',2);
 select curriculum_id into c_same from curriculum where specialty_id=2 and discipline_id=1;
 rejects('begin university_api.assign_teacher(1,6,2025);end;',-20173,'Catalogue-only helper rejects ambiguous specialty');
 rejects('declare x number;begin discipline_ins(''ambiguous'',1,1,x,2025);end;',-20173,'Creating a curriculum requires an explicit specialty');
 rejects('begin grade_ins(''00010007'',1,4,date ''2026-06-15'',2025);end;',-20174,'New grade requires an explicit author when co-teachers exist');
 rejects('begin grade_ins(''00010007'',1,4,date ''2026-06-15'',2025,3);end;',-2291,'Composite FK still rejects an unassigned author for a new grade');
 rejects('begin grade_upd(''00010001'',1,4,date ''2026-06-15'',2025,2);end;',-20176,'Owner API also refuses to transfer an existing grade to a co-teacher');
 rejects('begin university_api.assign_curriculum_teacher('||c1||',6,2031);end;',-20175,'Single first course in a new year is rejected');
 rejects('begin university_api.assign_teacher_year(6,2031,sys.odcinumberlist('||c1||','||c_same||'));end;',-20175,'Same catalogue discipline in two specialties counts only once per year');
 university_api.assign_teacher_year(6,2031,sys.odcinumberlist(c1,c2));
 select count(distinct c.discipline_id) into n from discipline_teachers dt join curriculum c on c.curriculum_id=dt.curriculum_id where dt.teacher_id=6 and dt.academic_year=2031;
 ok(n=2,'Atomic year assignment accepts two different catalogue disciplines');
 rejects('begin university_api.unassign_curriculum_teacher('||c1||',6,2031);end;',-20175,'Cannot leave one discipline in an active teacher-year');
 university_api.unassign_teacher_year(6,2031);
 select count(*) into n from discipline_teachers where teacher_id=6 and academic_year=2031;ok(n=0,'Unused teacher-year can be removed as one bundle');
 select count(*) into n from discipline_teachers where teacher_id=6 and academic_year=2025;ok(n>0,'Year bundle never removes historical appointments');
 select count(*) into n from(select dt.teacher_id,dt.academic_year from discipline_teachers dt join curriculum c on c.curriculum_id=dt.curriculum_id group by dt.teacher_id,dt.academic_year having count(distinct c.discipline_id)<2);ok(n=0,'Every stored active teacher-year satisfies the new minimum');
 select count(*) into n from discipline_teachers;ok(n=54,'Exactly one approved fictional appointment added to the previous 53');
 select count(*) into n from grades;ok(n=64,'All 64 grades retained');
 select teacher_id into author from grades where faculty_number='00010001' and curriculum_id=c1;
 grade_upd('00010001',1,5,date '2026-06-15');
 select teacher_id into t from grades where faculty_number='00010001' and curriculum_id=c1;ok(t=author,'Administrator omission preserves the existing grading author');
 university_api.get_academic_report('00010001',rc);
 cur:=dbms_sql.to_cursor_number(rc);dbms_sql.describe_columns2(cur,cnt,cols);
 ok(cnt=24,'Academic REF CURSOR has 24 explicit presentation columns');
 n:=0;
 for i in 1..cnt loop
  if regexp_like(cols(i).col_name,'(^|_)ID$','i') then raise_application_error(-20390,'Surrogate ID leaked into REF CURSOR');end if;
  if cols(i).col_name='FACULTY_NUMBER' then n:=n+1;end if;
  case cols(i).col_type
   when 1 then dbms_sql.define_column(cur,i,str_value,4000);
   when 2 then dbms_sql.define_column(cur,i,num_value);
   when 12 then dbms_sql.define_column(cur,i,date_value);
   when 112 then dbms_sql.define_column(cur,i,lob_value);
   else raise_application_error(-20390,'Unexpected cursor type');
  end case;
 end loop;
 ok(n=1,'Surrogate IDs hidden; faculty number retained as an allowed natural identifier');
 seen:=0;while dbms_sql.fetch_rows(cur)>0 loop seen:=seen+1;end loop;
 dbms_sql.close_cursor(cur);cur:=null;
 ok(seen=4,'REF CURSOR still returns exactly the four student grades');
 rollback to completion_validation;
 ok(dbms_lob.compare(before_g,dbms_xmlgen.getxml('select * from grades order by faculty_number,curriculum_id'))=0,'All grade rows, dates and authors restored');
 ok(dbms_lob.compare(before_dt,dbms_xmlgen.getxml('select * from discipline_teachers order by curriculum_id,teacher_id,academic_year'))=0,'All appointment rows restored');
 ok(not university_api.write_allowed,'Write guard closed after successes and failures');
 dbms_output.put_line('COMPLETION_VALIDATION_PASSED: '||checks||' checks');
exception when others then
 if cur is not null and dbms_sql.is_open(cur) then dbms_sql.close_cursor(cur);end if;
 rollback to completion_validation;raise;
end;
/


declare n number;l_label study_years.year_label%type;
begin
 select count(*) into n from study_years where study_year_no=1 and year_label='TX_CHECK_42';
 if n<>1 then raise_application_error(-20398,'Demo lost earlier pending work: 40_completion_validation.sql/injected_failure');end if;
 dbms_output.put_line('TX_PASS|40_completion_validation.sql|injected_failure|earlier_pending_work_kept');
 rollback to transaction_case_start;
 select year_label into l_label from study_years where study_year_no=1;
 if l_label<>:tx_previous_label then raise_application_error(-20398,'Demo committed the caller transaction: 40_completion_validation.sql/injected_failure');end if;
 dbms_output.put_line('TX_PASS|40_completion_validation.sql|injected_failure|not_committed_and_restored');
exception when others then rollback to transaction_suite_start;raise;
end;
/


rollback to transaction_suite_start;
prompt DEMO_TRANSACTION_VALIDATION_COMPLETED: 84 checks; 24 scripts; 18 injected failures

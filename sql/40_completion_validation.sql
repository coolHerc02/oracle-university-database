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

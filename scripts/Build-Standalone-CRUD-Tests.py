from pathlib import Path
R=Path(__file__).resolve().parents[1]
s=(R/'sql/18_crud_all_tables.sql').read_text(encoding='utf-8')
s=s.replace('-- C=INSERT, R=SELECT, U=UPDATE, D=DELETE:', '-- Stored procedure CRUD: C=INSERT, R=SELECT, U=UPDATE, D=DELETE:')
replace={
 "insert into specialties(specialty_name) values('CRUD specialty') returning specialty_id into l_id;":"specialty_ins('CRUD specialty',l_id);",
 "update specialties set specialty_name='CRUD specialty updated' where specialty_id=l_id;":"specialty_upd(l_id,'CRUD specialty updated');",
 'delete from specialties where specialty_id=l_id;':'specialty_del(l_id);',
 "insert into academic_titles(title_name) values('CRUD title') returning title_id into l_id;":"academic_title_ins('CRUD title',l_id);",
 "update academic_titles set title_name='CRUD title updated' where title_id=l_id;":"academic_title_upd(l_id,'CRUD title updated');",
 'delete from academic_titles where title_id=l_id;':'academic_title_del(l_id);',
 "insert into study_years values(l_id,'CRUD year');":"study_year_ins(l_id,'CRUD year');",
 "update study_years set year_label='CRUD year updated' where study_year_no=l_id;":"study_year_upd(l_id,'CRUD year updated');",
 'delete from study_years where study_year_no=l_id;':'study_year_del(l_id);',
 'insert into semesters values(l_id,l_year,1);':'semester_ins(l_id,l_year,1);',
 'update semesters set term_no=1 where semester_no=l_id;':'semester_upd(l_id,l_year,1);',
 'delete from semesters where semester_no=l_id;':'semester_del(l_id);',
 'insert into semesters values(l_n,l_id,1);':'semester_ins(l_n,l_id,1);',
 'update semesters set semester_no=l_n+1,term_no=2 where semester_no=l_n;':'semester_upd(l_n,l_id,2,l_n+1);',
 'delete from semesters where semester_no=l_n+1;':'semester_del(l_n+1);',
 "insert into grade_scale values(6,'CRUD excellent',1);":"grade_scale_ins(6,'CRUD excellent',1);",
 "update grade_scale set grade_label='CRUD excellent updated' where grade_value=6;":"grade_scale_upd(6,'CRUD excellent updated',1);",
 'delete from grade_scale where grade_value=6;':'grade_scale_del(6);',
 'university_api.update_teacher(':'teacher_upd(',
 'university_api.delete_teacher(':'teacher_del(',
 'university_api.add_discipline(':'discipline_ins(',
 'university_api.update_discipline(':'discipline_upd(',
 'university_api.delete_discipline(':'discipline_del(',
 'university_api.update_student(':'student_upd(',
 'university_api.delete_student(':'student_del(',
 'university_api.delete_grade(':'grade_del(',
 'university_api.add_curriculum(':'curriculum_ins(',
 'university_api.update_curriculum(':'curriculum_upd(',
 'university_api.delete_curriculum(':'curriculum_del(',
 "university_api.create_student(l_student,'CRUD',null,'Student',l_specialty,l_year,\n        'crud.student@university.example',l_grades);":"student_ins(l_student,'CRUD',null,'Student',l_specialty,l_year,\n        'crud.student@university.example',l_courses(1),5,date '2026-10-13',l_courses(2),6,date '2026-10-13',2025,1,1);",
 'university_api.assign_teacher(l_courses(3),l_fixture_teacher,p_specialty=>1);':'discipline_teacher_ins(university_api.curriculum_for(\'00010001\',l_courses(3)),l_fixture_teacher,2025);',
 'university_api.replace_teacher(l_courses(3),l_fixture_teacher,l_other,p_specialty=>1);':'discipline_teacher_upd(university_api.curriculum_for(\'00010001\',l_courses(3)),l_fixture_teacher,l_other,2025);',
 'university_api.unassign_teacher(l_courses(3),l_other,p_specialty=>1);':'discipline_teacher_del(university_api.curriculum_for(\'00010001\',l_courses(3)),l_other,2025);',
}
for old,new in replace.items():s=s.replace(old,new)
import re
s=re.sub(r"university_api.create_teacher_for_disciplines\('CRUD',null,'([^']+)',l_title,\s*'([^']+)','([^']+)',\s*sys.odcinumberlist\(l_courses\(1\),l_courses\(2\)\),(l_id|l_fixture_teacher),p_specialty=>1\);",
 lambda m:f"teacher_curricula_ins('CRUD',null,'{m[1]}',l_title,'{m[2]}','{m[3]}',\n        sys.odcinumberlist(university_api.curriculum_for('00010001',l_courses(1)),university_api.curriculum_for('00010001',l_courses(2))),2025,{m[4]});",s)
s=s.replace('CRUD_ALL_TABLES_PASSED:','STANDALONE_CRUD_VALIDATION_PASSED:')
(R/'sql/38_standalone_crud_validation.sql').write_text(s,encoding='utf-8',newline='\n')
# A small self-contained teaching demo, not an installer.
(R/'sql/39_standalone_crud_demo.sql').write_text('''-- F5 as UNIVERSITY_PROJECT. No DDL, COMMIT or global ROLLBACK.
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
''',encoding='utf-8',newline='\n')
print('STANDALONE_CRUD_TEST_AND_DEMO_WRITTEN')

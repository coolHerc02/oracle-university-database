"""Generate thin standalone CRUD entry points; shared invariants remain in the API."""
from pathlib import Path
R=Path(__file__).resolve().parents[1]
parts=['''-- Install in a separate session after finishing any pending transaction.
-- Oracle DDL commits implicitly. These procedures themselves never COMMIT.
-- ID parameters are internal write keys, not report output/search filters.
set define off
set serveroutput on
whenever sqlerror exit sql.sqlcode rollback
begin
 if user<>'UNIVERSITY_PROJECT' then raise_application_error(-20000,'Use UNIVERSITY_PROJECT.');end if;
end;
/
''']
lookups=[
 ('specialty','specialties','specialty_id',[('specialty_name','name')],True),
 ('academic_title','academic_titles','title_id',[('title_name','name')],True),
 ('study_year','study_years','study_year_no',[('year_label','label')],False),
 ('semester','semesters','semester_no',[('study_year_no','year'),('term_no','term')],False),
 ('grade_scale','grade_scale','grade_value',[('grade_label','label'),('is_passing','passing')],False),
]
for prefix,table,key,fields,auto in lookups:
    args=[f'p_{n} {table}.{col}%type' for col,n in fields]
    keyarg=f'p_key {"out " if auto else ""}{table}.{key}%type'
    cols=','.join(c for c,n in fields); vals=','.join('p_'+n for c,n in fields)
    if not auto: cols=key+','+cols;vals='p_key,'+vals
    upd_args=','.join(args)+(f',p_new_key {table}.{key}%type default null' if prefix=='semester' else '')
    assignments=','.join(c+'=p_'+n for c,n in fields)+(f',{key}=nvl(p_new_key,p_key)' if prefix=='semester' else '')
    parts.append(f'''create or replace procedure {prefix}_ins({','.join(([keyarg] if not auto else [])+args+([keyarg] if auto else []))}) authid definer as
begin
 insert into {table}({cols}) values({vals}){' returning '+key+' into p_key' if auto else ''};
end;
/
create or replace procedure {prefix}_upd(p_key {table}.{key}%type,{upd_args}) authid definer as
begin
 update {table} set {assignments} where {key}=p_key;
 if sql%rowcount<>1 then raise_application_error(-20080,'{table.upper()} row not found.');end if;
end;
/
create or replace procedure {prefix}_del(p_key {table}.{key}%type) authid definer as
begin
 delete from {table} where {key}=p_key;
 if sql%rowcount<>1 then raise_application_error(-20080,'{table.upper()} row not found.');end if;
end;
/
''')
wrappers=[
 ('student_del','p_number students.faculty_number%type','university_api.delete_student(p_number)'),
 ('teacher_del','p_teacher teachers.teacher_id%type','university_api.delete_teacher(p_teacher)'),
 ('discipline_del','p_discipline disciplines.discipline_id%type','university_api.delete_discipline(p_discipline)'),
 ('grade_del','p_number grades.faculty_number%type,p_discipline disciplines.discipline_id%type,p_academic_year number default null','university_api.delete_grade(p_number,p_discipline,p_academic_year)'),
 ('curriculum_ins','p_specialty curriculum.specialty_id%type,p_discipline curriculum.discipline_id%type,p_semester curriculum.semester_no%type,p_teacher teachers.teacher_id%type,p_id out curriculum.curriculum_id%type,p_academic_year number default null','university_api.add_curriculum(p_specialty,p_discipline,p_semester,p_teacher,p_id,p_academic_year)'),
 ('curriculum_upd','p_id curriculum.curriculum_id%type,p_semester curriculum.semester_no%type','university_api.update_curriculum(p_id,p_semester)'),
 ('curriculum_del','p_id curriculum.curriculum_id%type','university_api.delete_curriculum(p_id)'),
 ('discipline_teacher_upd','p_curriculum discipline_teachers.curriculum_id%type,p_old_teacher teachers.teacher_id%type,p_new_teacher teachers.teacher_id%type,p_academic_year number default null','university_api.replace_curriculum_teacher(p_curriculum,p_old_teacher,p_new_teacher,p_academic_year)'),
 ('teacher_curricula_ins','p_first teachers.first_name%type,p_middle teachers.middle_name%type,p_last teachers.last_name%type,p_title teachers.title_id%type,p_phone teachers.phone%type,p_email teachers.email%type,p_curricula sys.odcinumberlist,p_academic_year number,p_teacher out teachers.teacher_id%type','university_api.create_teacher_for_curricula(p_first,p_middle,p_last,p_title,p_phone,p_email,p_curricula,p_academic_year,p_teacher)'),
]
for name,args,call in wrappers:
    parts.append(f'create or replace procedure {name}({args}) authid definer as\nbegin\n {call};\nend;\n/\n')
parts.append('''begin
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
''')
(R/'sql/37_standalone_crud.sql').write_text('\n'.join(parts),encoding='utf-8',newline='\n')
print('STANDALONE_CRUD_SOURCE_GENERATED: 15 lookup writes; 9 core wrappers')

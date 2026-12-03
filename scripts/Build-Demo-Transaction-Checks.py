"""Generate a reproducible same-session test of pending work and rollback-only demos."""
from pathlib import Path
import re
R=Path(__file__).resolve().parents[1]
files=['04_data_corrections.sql','05_search.sql','06_reports.sql','07_validation.sql','09_sample_data.sql',
 '11_lesson_demo.sql','12_lesson_validation.sql','16_many_teachers_validation.sql','17_many_teachers_demo.sql',
 '18_crud_all_tables.sql','19_crud_validation.sql','22_grade_teacher_validation.sql','23_curriculum_validation.sql',
 '27_academic_year_validation.sql','28_academic_year_demo.sql','29_defense_demo.sql',
 '30_teacher_select_rules_demo.sql','31_teacher_select_rules_validation.sql','33_select_each_table.sql',
 '35_cursor_procedures_demo.sql','36_cursor_procedures_validation.sql','38_standalone_crud_validation.sql',
 '39_standalone_crud_demo.sql','40_completion_validation.sql']
parts=['''-- Generated transaction regression: run in a separate verification session.
-- Intentional ORA-20399 errors test each demo's failure cleanup.
-- No DDL, COMMIT or global ROLLBACK. Earlier caller work is preserved.
set define off
set serveroutput on size unlimited
whenever sqlerror continue none
variable tx_previous_label varchar2(4000)
savepoint transaction_suite_start;
''']
cases=[]
def case(name,source,mode):
    label='TX_CHECK_'+str(len(cases)+1)
    parts.append(f'''\nprompt TRANSACTION_CASE|{name}|{mode}
savepoint transaction_case_start;
begin
 select year_label into :tx_previous_label from study_years where study_year_no=1;
 update study_years set year_label='{label}' where study_year_no=1;
end;
/
''')
    parts.append(source)
    parts.append(f'''
declare n number;l_label study_years.year_label%type;
begin
 select count(*) into n from study_years where study_year_no=1 and year_label='{label}';
 if n<>1 then raise_application_error(-20398,'Demo lost earlier pending work: {name}/{mode}');end if;
 dbms_output.put_line('TX_PASS|{name}|{mode}|earlier_pending_work_kept');
 rollback to transaction_case_start;
 select year_label into l_label from study_years where study_year_no=1;
 if l_label<>:tx_previous_label then raise_application_error(-20398,'Demo committed the caller transaction: {name}/{mode}');end if;
 dbms_output.put_line('TX_PASS|{name}|{mode}|not_committed_and_restored');
exception when others then rollback to transaction_suite_start;raise;
end;
/
''')
    cases.append((name,mode))
for name in files:
    src=(R/'sql'/name).read_text(encoding='utf-8-sig')
    assert not re.search(r'^\s*(commit\s*;|rollback\s*;|create\s|alter\s+(table|sequence)\b|drop\s)',src,re.I|re.M),name
    assert 'whenever sqlerror exit' not in src.lower(),name
    case(name,src,'success')
    sp=re.search(r'^\s*savepoint\s+\w+;',src,re.I|re.M)
    if sp:
        # Script 04 establishes the savepoint outside its anonymous block.
        injection=sp.end()
        if name=='04_data_corrections.sql':injection=re.search(r'^begin\s*\n',src,re.M).end()
        broken=src[:injection]+"\n raise_application_error(-20399,'Injected demo failure');\n"+src[injection:]
        case(name,broken,'injected_failure')
parts.append(f'''\nrollback to transaction_suite_start;
prompt DEMO_TRANSACTION_VALIDATION_COMPLETED: {2*len(cases)} checks; {len(files)} scripts; {len(cases)-len(files)} injected failures
''')
(R/'sql/42_demo_transaction_validation.sql').write_text('\n'.join(parts),encoding='utf-8',newline='\n')
print(f'DEMO_TRANSACTION_TEST_GENERATED: {len(files)} scripts; {len(cases)} cases')

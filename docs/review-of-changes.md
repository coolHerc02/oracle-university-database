# Предложени комити за непубликуваните промени

Предложения по AGENTS.md за довършването от 03.12.2026: отделни CRUD обекти, права на автора, годишен минимум и безопасни демонстрации.
Това е рецензия на промените преди публикуването по т.6 от изричното текущо искане. Изпълнените комити се проследяват отделно в docs/commit-log.md и Git.
Списъкът е получен от действителния Git diff и новите файлове на локалното Portfolio_Project.
Пътищата по-долу са относителни към това хранилище. Групите са изведени само от текущите непубликувани промени.
Schema/API/build/migration групите са зависими и трябва да се разглеждат като съгласуван release.
Native XML файловете се запазват в един неделим commit, за да не се разкъсат registries, UID и връзки.
Няма включени пароли, реален факултетен номер, академичен отчет, backup или .local данни.

## 1. docs: clarify yearly teaching minimum and immutable grade authors

- `models/university_import.sql`
- `sql/01_schema.sql`

## 2. db: enforce yearly teaching load and reject ambiguous administrative choices

- `sql/02_programs.sql`

## 3. security: restrict grade changes to the original authenticated author

- `sql/20_teacher_grading.sql`

## 4. db: add standalone reference CRUD and core write entry points

- `results/standalone-crud-installation.txt`
- `scripts/Build-Standalone-CRUD.py`
- `sql/37_standalone_crud.sql`

## 5. test: execute standalone CRUD for every university table

- `results/standalone-crud-validation.txt`
- `scripts/Build-Standalone-CRUD-Tests.py`
- `sql/38_standalone_crud_validation.sql`

## 6. demo: present standalone reference writes and all table lists

- `results/standalone-crud-demo.txt`
- `sql/39_standalone_crud_demo.sql`

## 7. test: cover yearly load reference constraints and explicit REF CURSOR columns

- `results/completion-validation.txt`
- `sql/40_completion_validation.sql`

## 8. migration: install completed CRUD and authorization without changing grades

- `results/completion-installation.txt`
- `sql/41_update_completion.sql`

## 9. test: preserve pending work through demos and injected failures

- `results/demo-transaction-validation.txt`
- `scripts/Build-Demo-Transaction-Checks.py`
- `sql/42_demo_transaction_validation.sql`

## 10. data: add the approved second KST appointment for the academic year

- `sql/43_align_example_load.sql`

## 11. test: preserve all original rows except one approved appointment addition

- `results/completion-data-preservation.txt`

## 12. docs: explain standalone CRUD architecture safety and yearly assignments

- `docs/plsql-completion.md`

## 13. docs: keep a prioritized roadmap with acceptance criteria

- `docs/todo.md`

## 14. test: enforce year-specific appointments and historical grade integrity

- `results/academic-year-validation.txt`
- `sql/27_academic_year_validation.sql`

## 15. demo: show different teachers in successive academic years

- `results/academic-year-demo.txt`
- `sql/28_academic_year_demo.sql`

## 16. demo: display actual DDL and prove CRUD for all eleven tables

- `results/defense-demo.txt`
- `sql/29_defense_demo.sql`

## 17. docs: explain year values migration and historical grade limits

- `docs/academic-year-change.md`

## 18. docs: prepare instructor demonstration with per-table CRUD matrix

- `docs/defense-guide.md`

## 19. test: summarize current Oracle and native-model evidence

- `results/current-validation-summary.txt`

## 20. report: filter grade searches by meaningful names and show full details

- `sql/05_search.sql`

## 21. report: apply instructor presentation rules to all five reports

- `results/reports.txt`
- `sql/06_reports.sql`

## 22. demo: explain related-object keyword searches and cursor variants

- `sql/30_teacher_select_rules_demo.sql`

## 23. test: verify homonyms literal keywords full details and rollback

- `sql/31_teacher_select_rules_validation.sql`

## 24. test: audit all seven final SELECT projections filters and ordering

- `results/teacher-select-source-audit.txt`
- `scripts/Validate-Teacher-Select-Rules.py`

## 25. migration: update reporting programs without modifying table data

- `sql/32_update_reporting.sql`

## 26. docs: transcribe instructor rules and explain the university cursor example

- `docs/teacher-select-rules.md`

## 27. query: add complete filtered SELECT lists for all eleven tables

- `results/table-selects.txt`
- `sql/33_select_each_table.sql`

## 28. demo: show all table cursors and meaningful filter examples

- `results/table-cursor-demo.txt`
- `sql/35_cursor_procedures_demo.sql`

## 29. test: validate cursor cardinality filters inputs and full data restoration

- `sql/36_cursor_procedures_validation.sql`

## 30. build: generate standalone queries and cursor procedures from one catalogue

- `scripts/Build-Table-Cursor-SQL.py`

## 31. data: seed original appointments in academic year 2025

- `sql/03_seed_data.sql`

## 32. data: place SIT and KST sample assignments in academic year 2026

- `sql/25_curriculum_example.sql`

## 33. test: validate core business rules

- `results/validation.txt`
- `sql/07_validation.sql`

## 34. db: adapt standalone procedures and cursors

- `sql/10_standalone_programs.sql`

## 35. demo: update lesson procedure examples

- `results/lesson-demo.txt`
- `sql/11_lesson_demo.sql`

## 36. test: validate procedures and cursor output

- `results/lesson-validation.txt`
- `sql/12_lesson_validation.sql`

## 37. test: validate scoped many-to-many assignments

- `results/many-teachers-validation.txt`
- `sql/16_many_teachers_validation.sql`

## 38. demo: show curriculum-specific teacher lists

- `results/many-teachers-demo.txt`
- `sql/17_many_teachers_demo.sql`

## 39. demo: execute all 44 CRUD operations and restore all eleven tables

- `results/crud-all-tables.txt`
- `sql/18_crud_all_tables.sql`

## 40. test: retain DELETE atomicity and minimum counts

- `results/crud-validation.txt`
- `sql/19_crud_validation.sql`

## 41. test: validate composite grade assignment FK

- `results/grade-teacher-validation.txt`
- `sql/22_grade_teacher_validation.sql`

## 42. test: validate specialty and semester rules

- `sql/23_curriculum_validation.sql`

## 43. test: verify permissions using six real teacher logins

- `results/teacher-authorization.txt`
- `scripts/CheckTeacherGrading.java`

## 44. test: verify two-session writer isolation

- `scripts/CheckConcurrentWrites.java`

## 45. build: assemble and verify the academic-year release from an empty schema

- `results/full-build-validation.txt`
- `scripts/Assemble-Academic-Year-SQL.py`
- `sql/13_build.sql`

## 46. data: export current fictional sample records

- `results/sample-data.txt`
- `sql/09_sample_data.sql`

## 47. docs: extract current report data

- `results/documentation-data.txt`

## 48. test: validate native metadata against actual Oracle schema

- `results/schema-snapshot.txt`

## 49. model: synchronize complete native logical relational and physical design

- `models/university/logical/entity/seg_0/08017D41-A7A4-49A6-8E6A-A64E3A314A23.xml`
- `models/university/logical/entity/seg_0/A7788236-1D66-7223-651F-26E754E7C746.xml`
- `models/university/logical/relation/seg_0/07933D0C-3571-48DC-8B78-79364B7DA8A7.xml`
- `models/university/logical/relation/seg_0/F89677A3-DDB2-4A06-A955-FA8210B0FC50.xml`
- `models/university/rel/1CFB6451-908CFC3FAB15/table/seg_0/10AC015B-BD51-26AB-723A-E1DF6E978424.xml`
- `models/university/rel/1CFB6451-908CFC3FAB15/table/seg_0/482E6F98-6F19-4959-94AC-F85C091ED33D.xml`

## 50. docs: explain every table and normalization

- `docs/data-dictionary.md`

## 51. docs: map all twelve direct relationships

- `docs/relationship-matrix.md`

## 52. docs: explain specialty-specific teaching and semesters

- `docs/curriculum-change.md`

## 53. docs: explain authenticated grading boundaries

- `docs/grading-authorization.md`

## 54. docs: document CRUD coverage and rollback

- `docs/crud-coverage.md`

## 55. docs: update usage and model opening instructions

- `docs/usage-and-results.md`

## 56. docs: refresh portfolio overview

- `README.md`

## 57. docs: record review results and proposed commit groups

- `docs/activity-log.md`
- `docs/pre-commit-review.md`
- `docs/review-of-changes.md`

## 58. chore: refresh results/pdf-visual-validation.txt

- `results/pdf-visual-validation.txt`

## 59. chore: refresh results/strict-report-cursor.txt

- `results/strict-report-cursor.txt`

## 60. chore: refresh results/strict-report-data-preservation.txt

- `results/strict-report-data-preservation.txt`

## 61. chore: refresh sql/04_data_corrections.sql

- `sql/04_data_corrections.sql`

## 62. docs: record completed commit groups

- `docs/commit-log.md`

# Отделни CRUD процедури за всички 11 таблици

Актуално от 03.12.2026. C означава INSERT на запис; CREATE TABLE е отделен DDL за структурата.
Самостоятелните обекти се виждат в SQL Developer → UNIVERSITY_PROJECT → Procedures. Общата логика е в Packages → UNIVERSITY_API.

| Таблица | INSERT / C | SELECT / R | UPDATE / U | DELETE / D |
|---|---|---|---|---|
| SPECIALTIES | specialty_ins | list_specialties | specialty_upd | specialty_del |
| ACADEMIC_TITLES | academic_title_ins | list_academic_titles | academic_title_upd | academic_title_del |
| STUDY_YEARS | study_year_ins | list_study_years | study_year_upd | study_year_del |
| SEMESTERS | semester_ins | list_semesters | semester_upd | semester_del |
| GRADE_SCALE | grade_scale_ins | list_grade_scale | grade_scale_upd | grade_scale_del |
| STUDENTS | student_ins | list_students | student_upd | student_del |
| TEACHERS | teacher_ins / teacher_curricula_ins | list_teachers | teacher_upd | teacher_del |
| DISCIPLINES | discipline_ins | list_disciplines | discipline_upd | discipline_del |
| CURRICULUM | curriculum_ins | list_curriculum | curriculum_upd | curriculum_del |
| DISCIPLINE_TEACHERS | discipline_teacher_ins | list_teaching_assignments | discipline_teacher_upd | discipline_teacher_del |
| GRADES | grade_ins | list_grades | grade_upd | grade_del |

sql/10 съдържа първите 14 процедури, sql/34 - 11 списъчни процедури, sql/37 - 15 справочни C/U/D и още 9 записващи обекта за основните таблици. Общо: 49 standalone PROCEDURE обекта. Стандартното C/U/D покритие е 33 операции; TEACHERS има два начина за създаване - с нови дисциплини или със съществуващи учебни планове. Допълнителните обекти са справки, търсене и explicit cursor.

Справочните процедури съдържат един INSERT/UPDATE/DELETE и запазват CHECK, UNIQUE и FK ограниченията. UPDATE/DELETE на липсващ справочен ред връща ORA-20080. При справочниците ключът не се сменя чрез UPDATE, с изключение на незает номер на семестър чрез p_new_key, за да остане валидна връзката номер/курс/term. Използван семестър е защитен от FK.

Защитените таблици делегират към UNIVERSITY_API. В процедурите няма COMMIT. При сложна операция отказът връща само нейните промени до savepoint. ID параметрите служат за точния ред при запис; list_* изходите и потребителските филтри използват смислени характеристики.

sql/18_crud_all_tables.sql демонстрира SQL/API CRUD - 44 операции и 56 проверки. sql/38_standalone_crud_validation.sql повтаря покритието през отделните записващи обекти: 44 операции и 56 проверки с пълно сравнение на 11-те таблици след rollback. SELECT проверките в теста ползват технически ключове вътрешно; представянето е чрез list_* процедурите. sql/39_standalone_crud_demo.sql е краткият пример за показване.

GRADE_SCALE съдържа всички разрешени стойности 2-6. Тест 38 временно освобождава 6, демонстрира реални C/U/D и възстановява скалата и оценките. Ограниченията не се изключват. Петте autoincrement sequences/triggers са за SPECIALTIES, ACADEMIC_TITLES, TEACHERS, DISCIPLINES и CURRICULUM. Другите ключове са естествени или съставни.

[Ръководство](plsql-completion.md). [Резултати за процедурите](../results/standalone-crud-validation.txt). [Всички нови проверки](../results/completion-validation.txt).

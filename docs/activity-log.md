# Project activity

- Normalized university schema, reports, PL/SQL procedures, triggers and cursors.
- Many-to-many teaching, full CRUD and separate authenticated teacher logins.
- 20 October 2026: CURRICULUM; SA in SIT semester 6 and KST semester 4.
- All original rows preserved; two fictional students added for the specialty example.
- Native models and physical metadata updated; owner opened and saved them successfully.
- 338 Oracle and 384 native structural checks passed, including six real teacher logins.
- Cold build verified in a separate schema, then cleaned up.
- 20 October 2026: pre-commit review fixed CURRICULUM physical UNIQUE/CHECK proxies;
  66 additional storage-metadata checks cover all eleven tables.
- Commits are authorized by the owner; see docs/commit-log.md for the completed commit groups.
- 3 November 2026: added academic-year appointment identities and matching grade FKs; original rows preserved.
- 338 Oracle checks, including 30 academic-year and 53 authenticated-teacher checks, passed.
- 3 November 2026: academic-year changes were prepared locally before commit authorization.
- 19 November 2026: reviewed instructor whiteboard notes; meaningful report filters, key-only grouping subqueries and full object details.
- Added title and specialty keyword cursors; 377 Oracle and 31 SELECT source checks passed; all eleven base tables preserved.
- 19 November 2026: the reporting update was prepared locally for review.
- 26 November 2026: eleven standalone SELECTs and matching read-only cursor procedures, with optional meaningful filters.
- 91 new Oracle checks and 57 query/procedure source checks passed; the current suite has 468 Oracle checks.

- 26 November 2026: the owner explicitly authorized granular local commits; the exact history and file membership are recorded in docs/commit-log.md.
- Clarified surrogate-ID policy: faculty numbers remain allowed. The displayed academic REF CURSOR now uses an explicit 24-column projection without surrogate IDs; all four sample grades and all eleven base tables are preserved. This correction is local and uncommitted.

## 03.12.2026 - довършване на процедурите и бизнес правилата

- 15 справочни C/U/D процедури и 9 допълващи обекта; общо 49 самостоятелни процедури.
- Прегледани изходи без служебни ID, отказ при неоднозначен контекст и публичен REF CURSOR регресионен тест.
- Чужди оценки не могат да се редактират или изтриват; авторът остава непроменен.
- Минимум две различни дисциплини във всяка година с назначения; атомарни годишни операции.
- По изрично разрешение: teacher2 / КСТ / Математика / 2026-2027; точно едно ново назначение, без промяна на оценките.
- 24 скрипта пазят по-ранна непотвърдена работа, включително 18 умишлени грешки; 84 транзакционни проверки.
- 662 функционални Oracle проверки; текущият build е изпробван в отделна временна схема, след това премахната.
- Обновени ръководства и постоянен docs/todo.md. Публикуването се проследява в Git и docs/commit-log.md.

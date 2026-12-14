# Release 2 - Central Task Dashboard: assessment, migration and design notes

## 1. Technical assessment of the supplied package (before changes)
| Area | Finding | Action taken |
|---|---|---|
| Working base | Auth/RBAC, audit log (append-only), atomic transactions, linked requests, backup/restore, Excel/PDF/CSV exporters, 34 reports | Kept and reused |
| TASK model | Front-Office-only guest request; DB CHECKs fixed `request_origin='Front Office'`, statuses NEW/ASSIGNED/ON HOLD..., priority Low..Urgent; completion only by guest confirmation | `tasks` extended (see 3); legacy values kept; direct completion by handling department added (decision confirmed) |
| Missing fields | No category/concern/RM status/room id, no completed_by/cancelled_by/at, no waiting/cancel reason, no source reference | Added as nullable columns, back-filled |
| Departments | Hardcoded in ~100 places | Dashboard, forms, filters and reports read departments from the database. Legacy modules (POMEC/IT services) still reference their own department names |
| Notifications | Re-computed on every page load, no read state | New persistent, de-duplicated, per-user notification tables |
| Timeline | Status history only | New `task_activity` (append-only by API), filled from history, assignments and confirmations |
| Performance | Whole tables loaded into pandas on every interaction | Unchanged in principle (one set of queries per interaction, no per-row queries); table rendering is paginated. See "Known limits" |
| Security | Header title rendered as unescaped HTML | Escaped. Backend department scoping added. Table names in dynamic SQL come only from code constants/allow-lists |
| Latent bug | `analytics.load_tasks` crashed when `dept_work_completed_at` mixed NULL and values (NaN is truthy) | Fixed |
| Spelling/terminology | Mixed "TASK Dashboard / Task Management / Maintenance Requests" labels | Navigation relabelled; new screens use the labels from the brief |
| Redundant modules | `modules/pomec/dashboard.py`, `modules/it/dashboard.py`, `modules/task/dashboard.py` | Left in the code base, removed from navigation (their services/reports are still used). Safe to delete later |

## 2. What changed in the product
* One **Task Dashboard** (navigation: Task Dashboard, Create Task, Task Board, Task Reports, Department Performance, Notifications; Master Files; Administration). POMEC/IT dashboards are no longer in the menu.
* `services/task_center.py` normalises TASK + POMEC + IT into one read-only view (nothing is written on load). **A POMEC/IT request linked to a TASK is shown under that TASK, not again as its own row.**
* Status vocabulary PENDING / IN PROGRESS / WAITING / COMPLETED / CANCELLED. Legacy values map for display only: NEW, ASSIGNED, "Needs Review" -> PENDING; ON HOLD / On Hold / Waiting -> WAITING. Stored values are never rewritten.
* Legacy `priority` is mapped once, as a visible back-fill, to Type of Request: Low -> MINOR, Normal -> NORMAL, High/Urgent -> MAJOR (original `priority` kept). Review this mapping with the business.
* Created By / Done By / Completed By / Cancelled By / Reopened By are separate columns and are never overwritten by each other.
* Reopening clears the *current* completion columns but the earlier "Task Completed" event (user, time, work done) stays on the timeline and in status history.
* SLA: defaults MINOR 24 h, NORMAL 8 h, MAJOR 2 h (editable, per department override). WAITING policy `count` (default) or `exclude`, chosen in Master Files > SLA. DUE SOON threshold is configurable (default 25 % remaining).
* Roles: new permissions `task_view_all`, `task_complete`, `task_cancel`, `manage_departments`, `manage_categories`, `manage_concerns`, `manage_sla`, `manage_master`, `page_task_create`, `page_task_board`, `page_task_reports`, `page_dept_performance`, `page_notifications`, `page_master_files`. Working departments can now create and complete tasks; only Front Office, Supervisor and Administrator can cancel; only Administrator can reopen (as before). Without `task_view_all` a user sees and may update only their own department's tasks (and sees tasks they created). Adjust in User Management > Roles.

## 3. Migration (existing databases)
Runs automatically at start-up (`run.bat` -> `python -m database.init_db`):
1. **Backup first** - `data/backups/hotel_ops_pre_migration_<timestamp>.db` (integrity-checked) before any structural change. A fresh database needs none.
2. `2026_12_001_task_vocabulary` - SQLite cannot alter CHECK constraints, so `tasks` is rebuilt **from its own rows** in one transaction (ids, timestamps, statuses copied unchanged; row count verified; AUTOINCREMENT counter preserved so ids are never reused; `PRAGMA foreign_key_check` must be clean or the whole step rolls back). PostgreSQL: the CHECK constraints are replaced (code path written, **not executed here**).
3. `2026_12_002_task_backfill` - idempotent: source reference, request type, room id, completed-by/cancelled-by (from confirmations/history), activity timeline from history/assignments/confirmations (original timestamps).
4. Every step is recorded in `schema_migrations` (id, description, executed_at, SUCCESS/SKIPPED/FAILED, details, rollback_notes, backup_file). A FAILED step is retried at the next start. Show with `python -m database.migrations --status`.
**Rollback:** close the app, copy the pre-migration backup over `data/maintenance.db` (PostgreSQL: `pg_restore` the dump). The Backup and Restore page can also restore it.

Not changed by the migration: users, roles, departments, floors, rooms, POMEC and IT tables, audit logs, existing IDs.
Starter master data (room statuses, issue categories/concerns, SLA defaults) is inserted **once**; edit or deactivate freely - it is not re-added.

## 4. Known limits / not done
* **Not run in this environment:** real Streamlit rendering, real browser, Plotly output, PostgreSQL, SQLAlchemy engine path, Argon2, `run.bat`. Run `verify_environment.bat --ui` on the hotel PC (see README). Screens were exercised with the fake-Streamlit harness plus real SQLite.
* No production database was supplied, so the migration was tested on a database built from the *original* schema plus representative rows (`tests/test_central.py::TestLegacyMigration`). **Test it on a copy of your real database first.**
* Kanban uses an "Open" button + the standard update form instead of drag-and-drop (Streamlit has no native drag-and-drop); this guarantees validation/permissions/audit cannot be bypassed.
* Unlinked POMEC/IT records are visible and counted on the Task Dashboard but are read-only there; update them in their own module.
* POMEC/IT records have no Issue Category (shown as UNSPECIFIED); their request type maps Minor/Major, everything else NORMAL; IT is NORMAL.
* Dashboard loads the user's visible records on each interaction and paginates the table; for very large histories (hundreds of thousands of rows) add caching/SQL-side filtering.
* Departments hardcoded in legacy POMEC/IT services/tests (names such as `POMEC`, `IT`) were not refactored to avoid breaking those modules.
* Tests changed because the business rule changed: table count 24 -> 32; staff may now create tasks (`task_create`); the legacy "staff cannot create" assertions were replaced.

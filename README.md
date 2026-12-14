# Hotel Operations & Maintenance Management System

> **Release 2 - Central Task Dashboard.** Read [MIGRATION_AND_ASSESSMENT.md](MIGRATION_AND_ASSESSMENT.md) first (what changed, automatic backup + migration, rollback, known limits). New helper files: `backup_db.bat` (verified backup now), `verify_environment.bat [--ui]` (real Streamlit/Plotly/Excel/PDF/PostgreSQL checks on the hotel PC). `run.bat` now logs to `logs\startup.log`, reinstalls packages when `requirements.txt` changes, detects an already-running server, stops with recovery instructions if the database upgrade fails, and restarts the server up to 5 times after a crash.
**POMEC | TASK | IT ASSISTANCE** - replaces the Excel workbook *GUESTROOM & COMMON AREA REPAIR MONITORING 2026* with a local, database-driven application (Python 3.12, Streamlit, SQLite / PostgreSQL).

> **Read "Verification status" before going live.** The business logic, database, import, reports and backup are covered by 96 passing tests. The Streamlit screens have been executed only with a fake Streamlit (to catch Python errors); they have **not** been opened in a real browser, and `run.bat`, the SQLAlchemy engine path and PostgreSQL have **not** been run. Do a supervised trial before relying on it.

## 1. Quick start (Windows, one computer)
1. Install Python 3.12+ from python.org (tick *Add python.exe to PATH*).
2. Copy this folder to a permanent location, e.g. `C:\HotelOps\` (never a temp/Downloads folder).
3. Double-click **run.bat**. First run: creates `.venv`, installs packages (internet needed once), creates `.env`, creates the database and asks you to **choose the administrator username/password** (min 10 characters, letters + digits).
4. The browser opens at `http://localhost:8501`. Sign in. Existing data is never reset on later runs.
5. Admin -> **System Settings**: hotel name/logo. Admin -> **Department Management**: add employees/technicians. Admin -> **User Management**: create accounts; link POMEC/IT staff to their employee record (needed so they see only their assigned requests).
6. Admin -> **Excel Import Wizard**: import the workbook (a copy is in `data/imports/`).

## 2. LAN deployment (several PCs)
1. Install PostgreSQL on the server PC; create a database and user: `CREATE USER hotel_app WITH PASSWORD '...'; CREATE DATABASE hotel_ops OWNER hotel_app;`
2. Keep PostgreSQL listening on `localhost` only (`listen_addresses = 'localhost'`) - **do not expose the database to client PCs**; only the app server talks to it.
3. Edit `.env`: `DATABASE_URL=postgresql+psycopg2://hotel_app:PASSWORD@localhost:5432/hotel_ops`, `APP_HOST=0.0.0.0`, `PG_BIN_DIR=C:\Program Files\PostgreSQL\16\bin` (for backups).
4. Allow inbound TCP port 8501 (or `APP_PORT`) in Windows Firewall **for the hotel LAN only**. Staff browse to `http://<server-name-or-ip>:8501`.
5. Traffic is plain HTTP. For anything beyond a trusted wired LAN put an HTTPS reverse proxy (Caddy/nginx/IIS ARR) in front.

## 3. Roles (all permissions are editable in User Management -> Roles)
| Role | Default scope |
|---|---|
| Administrator | everything (fixed) |
| Front Office | register/edit/assign/monitor guest requests, create linked requests, **confirm guest fulfillment**, task reports |
| POMEC Staff | only maintenance requests assigned to them (update status, record work done, POMEC reports) **plus the central TASK queue** |
| IT Staff | only IT requests assigned to them (update status, record work performed, IT reports) **plus the central TASK queue** |
| Engineering Staff | the central TASK queue + own assigned maintenance work |
| Housekeeping Staff | the central TASK queue (update status, record action taken); cannot create, confirm, link or delete |
| Supervisor | all dashboards/analytics, create/edit/assign/update in all three modules, link requests, all reports + export (no delete, no admin) |
| Management | read-only dashboards, analytics, all reports + export |

## 4. Business rules implemented
* **TASK is the central queue** for Front Office, Engineering, Housekeeping and IT. There is no manual "Assigned to": whoever updates a task's status or records the department work is saved automatically as **Handled By** (name, user, linked employee, timestamp, and a line in the handling history). Front Office only routes the request to a *Concerned Department*.
* TASK origin = **Front Office**, category = **Guest Request**: set by the service, ignored if supplied, uneditable, and enforced by database CHECK constraints.
* IDs are independent per module and year: `TASK-2026-0001`, `POMEC-2026-0001`, `IT-2026-0001` (format configurable in Settings).
* A TASK becomes COMPLETED **only** via Front Office *Confirm Guest Request Fulfilled*, after the department recorded *Action taken*. Linked POMEC/IT work orders never complete, close or cancel the TASK; their status is shown live in *Related Department Requests*.
* Linked requests are created in one transaction (all or nothing). Counts stay independent: 1 TASK + 1 POMEC + 1 IT = 1 guest request, 1 work order, 1 IT order.
* Every create/edit/status/assignment/priority/link/confirmation/delete/user/backup action is written to `audit_logs`, which the database refuses to UPDATE or DELETE. Status and assignment histories are kept per module.
* Completion dates cannot precede the request or lie in the future. Aging uses timestamps; records lacking a time are **date-based and labelled so**. Negative durations (completion earlier than report) are excluded from averages, never "fixed".
* Overdue: POMEC by request type (Minor 3 days, Major 2 - configurable), IT by `it_overdue_days` (3), TASK by priority target (Urgent 1 h, High 4 h, Normal 8 h, Low 24 h - configurable). **These defaults are my placeholders - set your real targets in Settings.**

## 5. What the workbook inspection found (and how it was handled)
* **IT TRACKER is a formula view of SUMMARY** (rows where department = IT) - it is *not* imported (that would duplicate rows). The 2 IT rows come from SUMMARY and get `IT-2026-0001/0002` in date order; workbook IDs `IT-0001/0002` kept in *legacy_id*. Its "Requested By/Department" column holds the concerned department ("IT"); imported as-is and flagged.
* **No TASK / Front Office history exists** in the workbook, so none is created.
* SUMMARY: 1,000 non-blank rows (rows 3-1048) -> **983 valid** (981 POMEC + 2 IT) and **17 not importable** (no date, or no concern/work done/room): listed in the wizard and saved to `data/imports/import_<n>_not_imported.csv` - nothing is silently dropped.
* Messy values normalised, originals kept in `source_raw`: 79 text dates, ~350 text times in many formats, request-type typos (`minior`, `miinor`, `mnior`), padded/mixed-case names, merged room cells (rows 855-857), a room number typed in the FLOOR column (flagged, floor left blank). Unreadable values stay blank and are flagged (`TIME_UNREADABLE`, ...).
* **Blank STATUS (60 valid rows) -> "Needs Review"** as you chose. The workbook's own dashboard logic treats them as Completed (41) or Pending (19); that inference is stored as a flag and shown on the POMEC dashboard so you can reconcile.
* **Reconciliation with the workbook dashboard (950 / 887 completed / 63 pending):** every row Excel counted is imported. The app has 38 more rows because the Excel dashboard silently dropped rows whose text dates it cannot parse (e.g. `October 18,2026`, `November 4 2026`). Completed 878 here + 41 inferred vs Excel 887 - the difference is those recovered rows and 4 rows without a date.
* **Historical guest requests (TASK)** can be imported separately from a *reliable Front Office* sheet (wizard -> "Historical guest requests"). The administrator must tick a confirmation; completed rows get a confirmation labelled `HISTORICAL IMPORT (not verified in this system)` rather than a made-up Front Office user.
* Priority did not exist in the workbook: imported rows have **no priority** (shown as "Not recorded"), not a made-up "Normal".

## 6. Assumptions and open questions (please confirm)
1. **Fulfillment indicators.** "Department Work Completed" is shown when the department finished but a linked POMEC/IT order is still open; "Awaiting Guest Service Confirmation" when everything is done and only Front Office confirmation is missing.
2. **Departments/roles for TASK.** Added department *Engineering* (kept *POMEC* too - tell me if they are the same department and should be merged) and roles *Engineering Staff* and *Housekeeping Staff*. IT Staff and POMEC Staff also got TASK access. All of them see **all** tasks (central queue); only POMEC/IT work-order views are limited to assigned records.
3. Front Office may confirm fulfillment even while a linked work order is open (recorded in the audit log). Say if you want that blocked.
4. Completion rate = completed / (total - cancelled - needs-review).
5. Linked POMEC requests default to type *Minor* and the POMEC department; editable before saving.
6. Status vocabularies are fixed (workflow rules and DB constraints depend on them); priorities, request types, targets, floors, rooms, areas, departments, employees, thresholds and ID format are configurable.
7. After a restore, the audit log reverts to the backup's contents and then records the restore event.

## 7. Verification status
| Area | Status |
|---|---|
| Business logic, DB (SQLite, stdlib driver), auth, audit, linking, reports, Excel/CSV/PDF, import, backup/restore | **Tested** (96 tests, see TEST_RESULTS.txt) |
| Page code paths | Executed with a fake Streamlit for all roles - **not** viewed in a browser (layout, widget behaviour, session timeout untested) |
| SQLAlchemy engine path | Written, **never executed** (SQLAlchemy was unavailable offline). SQL is portable and uses only named parameters |
| PostgreSQL (schema, triggers, pg_dump/pg_restore, LAN use) | **Untested** |
| Argon2 hashing | Code path present, **untested** (scrypt fallback is what ran in tests) |
| run.bat / Windows | **Untested** |
| Performance / multi-user load | 5-thread write test only; dashboards load all rows into pandas (fine for thousands of rows) |
| Models | Schema is portable DDL in `database/models.py` accessed through SQLAlchemy `text()`; no ORM classes |

Suggested acceptance run on the hotel PC: `python -m unittest discover -s tests -t .` (or `pytest`), then log in as each role, import the workbook into a **copy** of the database, and walk through the room-807 example in Part 7.5.

### First browser run - please check these (could not be exercised without a real Streamlit)
1. Date-range pickers open empty and filter correctly (the app falls back to two single-date boxes if your Streamlit version rejects an empty range).
2. Row-click-free tables: records are opened with the *Request ID* selector under each table (no row-click selection is used).
3. Sidebar navigation highlight, idle-timeout (default 30 min) and forced password change at first login.
4. Logo upload (Settings -> Hotel) and the PDF/Excel downloads in your browser.
5. Plotly charts for empty filters show "No data for the selected filters".

## 8. Troubleshooting
| Symptom | Fix |
|---|---|
| `Python not found` | Reinstall Python 3.12+, tick *Add to PATH*, reopen the window |
| Dependency install fails | Needs internet on first run; check proxy; run `.venv\Scripts\pip install -r requirements.txt` to see the error |
| Page won't open from another PC | `APP_HOST=0.0.0.0` in `.env`, firewall rule for the port, use the server's IP |
| "database is locked" (SQLite) | Many simultaneous writers - move to PostgreSQL |
| Account locked | Another admin: User Management -> Unlock (auto-unlock after 15 min) |
| Forgot admin password | Another admin resets it; if none: `python -m database.init_db` cannot reset - restore a backup or ask for support |
| Something went wrong on this page | See `data/logs/app.log` |
| Backup fails on PostgreSQL | Set `PG_BIN_DIR` to the folder containing pg_dump.exe |
| Time looks wrong | App always uses Asia/Manila; `tzdata` is installed by requirements.txt |

## 9. Project map
`app.py` entry, router and login/session · `config.py` · `database/` (db layer, schema, init/seed) · `services/` (all business logic; no Streamlit imports) · `components/` (KPI cards, charts, tables, forms, sidebar, header) · `modules/` (pages: pomec, task, it, reports, administration) · `tests/` · `data/` (database, backups, imports, exports, logs). Your requested page files `modules/pomec/*.py`, `modules/task/*.py`, `modules/it/*.py` etc. exist; *Department Monitoring* lives in `technician_performance.py`.

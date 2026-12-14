# Task Management dashboard update (11 Dec 2026)

## Install (Windows)
1. Stop the application.
2. Copy the whole project folder somewhere safe (this includes data\).
3. Extract this ZIP INTO the project folder and replace files when asked. It contains no database and no data\ folder.
4. Start the application as usual. It backs up the database to data\backups, then applies the change.

Rollback: stop the application, put back the folder copy from step 2.

## Changes
- Title "Task Management" with breadcrumb, task search, notifications, date and New Task.
- Four cards counted from records: Total, Pending (includes Waiting), In Progress, Completed with completion %.
  Total includes cancelled tasks and unlinked POMEC / IT records, as before.
- Table: Task ID, Date/Time, Department, Description, Location, Priority, Status, Actions. 10 per page, sorting, filters.
- Quick status update from the status badge or Actions menu. Completing and reopening ask for confirmation.
- Activity history (click the Task ID): actor and user ID, previous/new status, time, remarks, completion and
  reopening history.
- Priority (Urgent/High/Medium/Low) can be set on create and edit. "Medium" is the stored value "Normal".
- Optional due date. Without one, the existing request-type target time is the scheduled completion time.
- Table, Board (3 columns) and Calendar share one data source and one status function. The Task Board and
  Calendar View menu pages use the same components.
- Checks for new data every 15 seconds; this does not extend the idle sign-out.

## Removed from the dashboard
Same Day Completion, Average Days to Complete, Assigned To, the other KPI cards, the alert/drill-down strip,
the "Outstanding & overdue" tab (use Overdue only), the Open-by-ID box (use search), the greeting, the average
column in staff analytics, and the two matching target inputs in System Settings.
Reports and Department Dashboard are unchanged and still show their average resolution figures.

## Rules worth knowing
- Completing a task still requires "Work done"; reopening still requires a reason and the reopen permission.
- Quick-completing a POMEC / IT record from the dashboard does not require a technician; the signed-in user is
  recorded. The POMEC and IT module pages still require one.
- A user without a department (and without "view all") sees only tasks they created.

## Database
- New empty column tasks.due_at (migration 2026_12_004_task_due_date).
- New trigger: task_activity rows can no longer be updated.
- Fix: restarts no longer copy a task's "Department Assigned" entry into its history a second time.
  Existing duplicate rows are kept but hidden on screen.

## One entry point for requests (11 Dec 2026)
- Requests are entered only with **New Task** (opens on the dashboard) or **Create Task**.
- The entry forms in Maintenance Requests (POMEC), IT Assistance Tracker and Guest Request Management are gone.
  Their existing records can still be viewed and updated.
- Request source is set from the signed-in account, in this order:
  1. Front Office department -> Guest Request
  2. Housekeeping department, or the new permission "room_audit" -> Room Audit/Check
  3. Anyone else -> Operational
  The role name is used only if the user has no department. Administrators are not treated as auditors just
  because they hold every permission. Users with "Edit Task" can correct the source; the change is logged.
- Form: one room search (fills the floor), one issue search (fills the category), suggested department, common
  areas, guest name for guest requests, warning when the same issue is already open, "Save and add another".
- Source label in the table and board, Source filter, and "Request Source" as the last column of exports.
- New requests are TASK records, so they do not appear in the POMEC-only or IT-only reports. Use Task Reports.
- Database: new empty column tasks.request_source; new permission room_audit (Administrator, Housekeeping Staff).
  Existing tasks keep their current category and are not relabelled.

Guest name (Front Office requests, optional): shown in the table, board, calendar list and task details, included
in task search and exports, and correctable by users with "Edit Task" (logged).

## LAN access (see LAN_ACCESS_GUIDE.md)
- Address https://evli-task.management.system, server IP detected automatically, `Setup_LAN_Access.bat`.
- Typing the server IP over http opens a first-time setup page (Windows, Android, iPhone/iPad, Mac).
- Added the Caddy setting needed for https://<IP>. New optional DNS helper for phones.
- Tested: address/config logic, certificate package, DNS helper, setup page states. Not tested: the Windows
  scripts, Caddy itself, and real device certificate installation. The PDF certificate guides still show the old name.

## After installing
- Give every user a department in User Management (this drives both access and the request source).
- Give "room_audit" to any other role that does room checks (User Management -> Roles & permissions).
- Add your common areas (System Settings) so they can be picked from a list.

## Suggested next steps (not built)
- Room checklist: tick pass / fail for each item and create requests for the failed ones, including a record of
  rooms checked with nothing wrong.
- Photo attachment while creating a request (today it is added afterwards in the task window).
- A default department for each issue in Master Files, instead of a suggestion based on past requests.
- POMEC / IT reports that read from the central task list.

## Testing
- 203 automated tests pass with the built-in sqlite3 driver, also with the ZIP applied to a clean copy.
- With the SQLAlchemy driver, the existing test tests.test_central.TestRollback fails, with or without this update.
- One existing upgrade test now ignores the new permission rows when counting.
- Upgrade rehearsal on a copy of the shipped database: no existing rows removed, integrity check ok.
- Real app in headless Chromium (Linux) with demo data.
- Not tested: Windows, PostgreSQL, and the st.dataframe grids (export preview, analytics, recent activity).
- No reference image was received, so the layout follows the written description.

## Modified / new files
- .env.example
- Disable_LAN_DNS.bat
- Enable_LAN_DNS.bat
- LAN_ACCESS_GUIDE.md
- LAN_DNS.bat
- LAN_Watch.bat
- Setup_LAN_Access.bat
- Start_Hotel_Task_System.bat
- app.py
- assets/style.css
- components/header.py
- components/tables.py
- database/init_db.py
- database/migrations.py
- database/models.py
- deploy/Configure_Firewall.ps1
- deploy/Manage_Services.ps1
- deploy/caddy/Caddyfile.template
- deploy/client_pack/Install_Certificate.ps1
- deploy/client_pack/Uninstall_Certificate.bat
- deploy/deploy.env.example
- deploy/setup_site/index.html
- modules/administration/settings.py
- modules/it/it_tracker.py
- modules/pomec/maintenance.py
- modules/task/task_management.py
- modules/task/task_registration.py
- modules/task_center/board.py
- modules/task_center/calendar_view.py
- modules/task_center/create_task.py
- modules/task_center/dashboard.py
- modules/task_center/detail.py
- modules/task_center/request_form.py
- modules/task_center/views.py
- scripts/lan_dns.py
- scripts/lan_setup.py
- scripts/network_diagnostic.py
- services/authorization.py
- services/central_reports.py
- services/it_service.py
- services/pomec_service.py
- services/request_intake.py
- services/sla.py
- services/task_center.py
- services/task_priority.py
- services/task_quick.py
- services/task_workflow.py
- tests/test_lan_access.py
- tests/test_request_intake.py
- tests/test_task_management.py
- tests/test_v26_attachments.py

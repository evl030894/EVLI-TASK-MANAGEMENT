# V26 patch 5 (cumulative – includes patches 1 to 4)

Install: close the app, copy the folders in this patch over your project (Replace), run Restart_Hotel_Task_System.bat.
No database change, no migration, no new permission, no new dependency. Data untouched.
Rollback: restore the original copies of the 16 files (keep them before replacing).

New
- Task Dashboard: new period "Last 90 Days"; the department chart is now a donut ("Tasks by department") with percentages and counts on hover, the department table below it still lists counts and % of total. The line chart (received / completed / pending) already existed with Daily / Weekly / Monthly views.
- Task Dashboard welcome header: "Good Morning/Afternoon/Evening, <first name>!" and "Here's what's happening at <hotel name> today." (hotel name from System Settings).
- Department Dashboard (Main Dashboard menu): pick a department from the database (Engineering, Housekeeping, IT, Front Office, ...) and see KPI cards, completion %, average resolution/response, SLA compliance, open / pending / overdue lists, latest status changes and recent completions. Opening a task uses the normal update panel. Users only see departments their existing access allows; no tasks are copied.
- Calendar View (Month / Week / Day): tasks on their SLA due date while open, completion date when completed; colour by overdue / due soon / status; department filter; open a task to update it; link to Create Task.
- Live Monitoring: pending, in-progress, waiting, overdue, high-priority (Major) counts and lists, department activity, latest status changes (with the user recorded). Auto-refresh Off / 15 s / 30 s / 1 min / 2 min / 5 min (default 1 min); only that panel refreshes.
- Global search (header, "Search"): task ID, room, concern, department, people. Searches only the records the signed-in user may already see; a hit opens the task.
- Both pages sit under Main Dashboard in the sidebar and reuse existing permissions (Calendar = Task Board permission, Live Monitoring = Task Dashboard permission), so every role keeps the access it already had.
- Task Dashboard: "Assigned To" column removed (patch 1).

Tests: 158 pass (150 existing + 8 new, plus a Last 90 Days assertion in tests/test_v26_insights.py; smoke test runs all new pages).
NOT verified: real Streamlit rendering of the new pages/auto-refresh fragment (Streamlit not installed in the build sandbox). Run verify_environment.bat --ui and open each page once.

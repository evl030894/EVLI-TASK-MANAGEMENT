# V26 patch 2 (cumulative – includes patch 1)

Install: close the app, copy the folders in this patch over your project (Replace), run Restart_Hotel_Task_System.bat.
No database change, no migration, no new permission, no new dependency. Data untouched.
Rollback: restore the original copies of the 12 files (keep them before replacing).

New
- Calendar View (Month / Week / Day): tasks on their SLA due date while open, completion date when completed; colour by overdue / due soon / status; department filter; open a task to update it; link to Create Task.
- Live Monitoring: pending, in-progress, waiting, overdue, high-priority (Major) counts and lists, department activity, latest status changes (with the user recorded). Auto-refresh Off / 15 s / 30 s / 1 min / 2 min / 5 min (default 1 min); only that panel refreshes.
- Global search (header, "Search"): task ID, room, concern, department, people. Searches only the records the signed-in user may already see; a hit opens the task.
- Both pages sit under Main Dashboard in the sidebar and reuse existing permissions (Calendar = Task Board permission, Live Monitoring = Task Dashboard permission), so every role keeps the access it already had.
- Task Dashboard: "Assigned To" column removed (patch 1).

Tests: 156 pass (150 existing + 6 new in tests/test_v26_insights.py; smoke test now runs both new pages).
NOT verified: real Streamlit rendering of the new pages/auto-refresh fragment (Streamlit not installed in the build sandbox). Run verify_environment.bat --ui and open each page once.

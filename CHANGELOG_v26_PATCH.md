# V26 patch 1 – Task Dashboard: remove "Assigned To"

Install: close the app, copy `services/dashboard_kpis.py` and `tests/test_dashboard_kpis.py` over the same paths, run Restart_Hotel_Task_System.bat.
No database, migration, permission or workflow change. Data untouched. Rollback: put the two original files back.

Changed
- The outstanding-requests table on the Task Dashboard no longer has an "Assigned To" column.
- Test updated to assert the column is absent.

Already in V24/V25 (verified in code, unchanged)
- Task status updates record the logged-in user automatically (tasks.updated_by, status history with user name, task_activity timeline, audit log) – services/task_workflow.py `update_status`. Nobody types their name.

Not changed in this patch
- Other reports/legacy modules (Task Management, POMEC, IT) still contain "Assigned To"/technician fields; they are separate record types.

Tests: full suite 150/150 passed before the change; dashboard/central suites 49/49 after. Real Streamlit rendering was not run (not installed here) – run verify_environment.bat --ui on the PC.

# V24 Engineering upgrade - change log
See docs/ENGINEERING_ROOM_MONITORING.md for behaviour and definitions.

## New files
services: eng_common, room_history, inspection_service, pm_service, recurring_service, recommendation_service, eng_dashboard, eng_reports
modules/engineering: dashboard, room_history, assessment, preventive, panels
modules/reports: engineering_monitoring
tests: test_engineering_monitoring (37 tests)

## Modified files
database/models.py (tables, constants, indexes, append-only triggers) | database/migrations.py (migration 006) | database/init_db.py (permissions, role grants, RBAC v4, settings, wording)
services/authorization.py (Engineering navigation group) | services/report_builders.py (registers the 8 reports, wording) | services/analytics.py (module label)
app.py, config.py, .env.example, components/sidebar.py, components/tables.py (rating colours)
modules/pomec/dashboard.py (split so it is a tab), room_logs.py (now forwards to the new page), maintenance.py, technician_performance.py, status_monitoring.py
modules/reports/__init__.py, common.py, pomec_reports.py | modules/operations_overview.py | modules/task/linked_requests.py | modules/task_center/detail.py, dept_performance.py | modules/administration/settings.py, users.py
tests: test_database, test_reports, test_ui_smoke, test_v26_attachments (counts / page map updated for the new tables, pages, reports and reference rows)

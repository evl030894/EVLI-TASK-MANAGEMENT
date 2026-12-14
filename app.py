"""HOTEL OPERATIONS & MAINTENANCE MANAGEMENT SYSTEM - Streamlit entry point.

Run:  streamlit run app.py   (or use run.bat on Windows)
"""
import html
import logging
import os
import threading
import time
from datetime import datetime, timedelta

import streamlit as st

import config
from services import session_token

st.set_page_config(page_title="Hotel Operations & Maintenance", page_icon=str(config.ASSETS_DIR / "evli_logo.png"), layout="wide", initial_sidebar_state="auto")

from components.sidebar import render_sidebar  # noqa: E402
from database.db import Database  # noqa: E402
from database.init_db import init_all  # noqa: E402
from services import authentication as auth  # noqa: E402
from services.authorization import PAGES, has_perm  # noqa: E402
from services.common import PermissionDenied, get_setting, get_setting_int  # noqa: E402

config.ensure_dirs()
logging.basicConfig(filename=str(config.LOG_DIR / "app.log"), level=logging.INFO,
                    format="%(asctime)s %(levelname)s %(name)s: %(message)s")
log = logging.getLogger("hotel_ops")


@st.cache_resource(show_spinner=False)
def get_db() -> Database:
    db = Database(config.DATABASE_URL)
    init_all(db)                       # idempotent: creates missing tables / reference rows, never resets data
    threading.Thread(target=_backup_worker, args=(db,), daemon=True, name="auto-backup").start()
    return db


def _backup_worker(db):
    from services import backup_service
    while True:
        try:
            backup_service.scheduled_backup_if_due(db, config.BACKUP_DIR)
        except Exception:
            log.exception("Scheduled backup failed")
        time.sleep(1800)


def _css():
    p = config.ASSETS_DIR / "style.css"
    if p.exists():
        st.markdown(f"<style>{p.read_text(encoding='utf-8')}</style>", unsafe_allow_html=True)


def _login(db):
    _css()
    from components import login_view
    hotel = html.escape(get_setting(db, "hotel_name", config.DEFAULT_HOTEL_NAME))
    with st.container(key="login_shell"):
        left, right = st.columns([1.1, 1], gap="small")
        with left:
            st.markdown(login_view.brand_panel(db), unsafe_allow_html=True)
        with right:
            st.markdown(login_view.heading(db), unsafe_allow_html=True)
            with st.form("login"):
                u = st.text_input("Username", placeholder="Enter your username")
                p = st.text_input("Password", type="password", placeholder="Enter your password")
                if st.form_submit_button("Sign In", type="primary", width="stretch"):
                    try:
                        user = auth.login(db, u, p, config.MAX_FAILED_LOGINS, config.LOCKOUT_MINUTES)
                        st.session_state.update(user_id=user["id"], last_active=datetime.now(), page=None,
                                                token=session_token.create(db, user["id"]))
                        st.rerun()
                    except auth.AuthError as exc:
                        st.error(str(exc))
            st.markdown(login_view.footer(db), unsafe_allow_html=True)


def _password_page(db, user, forced=False):
    st.subheader("Change password")
    if forced:
        st.warning("You must set a new password before continuing.")
    with st.form("pw"):
        old = st.text_input("Current password", type="password")
        n1 = st.text_input("New password (min 10 characters, letters + digits)", type="password")
        n2 = st.text_input("Repeat new password", type="password")
        if st.form_submit_button("Update password", type="primary"):
            if n1 != n2:
                st.error("Passwords do not match.")
            else:
                try:
                    auth.change_password(db, user, old, n1)
                    st.session_state["token"] = session_token.create(db, user["id"])
                    st.success("Password updated.")
                    st.session_state["page"] = None
                    st.rerun()
                except Exception as exc:
                    st.error(getattr(exc, "messages", [str(exc)])[0] if hasattr(exc, "messages") else str(exc))


def _route(db, user, page):
    from modules import operations_overview
    from modules.administration import audit_logs, backup, corrections, departments, import_wizard, settings, users
    from modules.it import it_tracker
    from modules.engineering import assessment as eng_assessment, dashboard as eng_dashboard, preventive as eng_pm, room_history as eng_room_history
    from modules.pomec import (maintenance, request_analysis, status_monitoring, technician_performance)
    from modules.reports import render as reports_render
    from modules.task import task_management
    from modules.task_center import (board, calendar_view, dept_dashboard, live_monitor, create_task, dashboard, dept_performance, master_files, notifications_page,
                                     reports as task_reports)
    from modules.engineering import recommendations
    from modules.task_center import dept_tasks
    from modules.housekeeping import dashboard as hk_dashboard
    from modules import management_overview
    from modules.it import category_summary
    table = {
        "it_tasks": dept_tasks.render_it, "eng_tasks": dept_tasks.render_engineering, "hk_tasks": dept_tasks.render_housekeeping, "hk_dashboard": hk_dashboard.render, "it_summary": category_summary.render, "eng_performance": category_summary.render_engineering, "mgmt_overview": management_overview.render,
        "recommendations": recommendations.render,
        "task_dashboard": dashboard.render, "task_create": create_task.render, "task_board": board.render, "task_calendar": calendar_view.render, "live_monitor": live_monitor.render, "dept_dashboard": dept_dashboard.render,
        "task_reports": task_reports.render, "dept_performance": dept_performance.render,
        "notifications": notifications_page.render, "master_files": master_files.render,
        "ops_overview": operations_overview.render, "pomec_requests": maintenance.render, "task_mgmt": task_management.render,
        "it_tracker": it_tracker.render, "room_logs": eng_room_history.render, "eng_dashboard": eng_dashboard.render, "eng_assessment": eng_assessment.render,
        "eng_pm": eng_pm.render, "dept_monitoring": technician_performance.render_departments,
        "tech_perf": technician_performance.render, "request_analysis": request_analysis.render,
        "status_monitoring": status_monitoring.render, "reports": reports_render, "users": users.render,
        "departments": departments.render, "settings": settings.render, "import": import_wizard.render,
        "audit": audit_logs.render, "backup": backup.render, "corrections": corrections.render,
    }
    if page not in table or page not in PAGES or not has_perm(user, PAGES[page][2]):
        st.error("You are not authorised to view this page.")
        return
    table[page](db, user)


def _remember_cookie(token: str) -> None:
    # A browser-session cookie; the server still applies the idle timeout.
    st.html("<script>document.cookie='" + session_token.COOKIE + "=" + token + "; path=/; SameSite=Strict'"
            "+(location.protocol==='https:'?'; Secure':'');</script>", unsafe_allow_javascript=True)


def main():
    db = get_db()
    _css()
    idle = timedelta(minutes=get_setting_int(db, "session_idle_minutes", config.SESSION_IDLE_MINUTES))
    uid = st.session_state.get("user_id")
    if uid is None:                                        # a page refresh starts a new session
        token = st.context.cookies.get(session_token.COOKIE)
        uid = session_token.restore(db, token, idle)
        if uid is None:
            return _login(db)
        st.session_state.update(user_id=uid, token=token, last_active=datetime.now())
    last = st.session_state.get("last_active", datetime.now())
    user = auth.load_user(db, uid)
    if user is None or datetime.now() - last > idle:
        session_token.revoke(db, st.session_state.get("token"))
        for k in list(st.session_state):
            del st.session_state[k]
        st.warning("Session ended (inactive or account disabled). Please sign in again.")
        return _login(db)
    if not st.session_state.pop("_auto_refresh", False):      # an automatic data refresh must not extend the session
        st.session_state["last_active"] = datetime.now()
        token = st.session_state.get("token")
        if token and (datetime.now() - st.session_state.get("token_touched", datetime.min)).total_seconds() > 60:
            session_token.touch(db, token)
            st.session_state["token_touched"] = datetime.now()
    if st.session_state.pop("logout", False):
        auth.logout(db, user)
        session_token.revoke(db, st.session_state.get("token"))
        for k in list(st.session_state):
            del st.session_state[k]
        st.rerun()
    if st.session_state.get("token"):
        _remember_cookie(st.session_state["token"])
    if user["must_change_password"]:
        return _password_page(db, user, forced=True)
    page = render_sidebar(db, user)
    if page == "_password":
        return _password_page(db, user)
    try:
        _route(db, user, page)
    except PermissionDenied as exc:
        st.error(str(exc))
    except Exception:
        log.exception("Unhandled error on page %s", page)
        st.error("Something went wrong on this page. The error was logged to data/logs/app.log.")


main()

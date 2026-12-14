# v24 changes (from v23)
- DB layer: reads no longer take the SQLite write lock (removed global BEGIN IMMEDIATE; explicit only in write transactions); PostgreSQL pool, 20 s statement timeout, slow-query log (SLOW_QUERY_MS); synchronous=NORMAL.
- Task Dashboard rebuilt to the supplied KPI layout: 2x5 cards, 8 filters + presets, previous-period comparison, targets, alerts, 6 analytics sections, outstanding table, KPI drill-down, exports use the filtered rows. Cached with data-version invalidation.
- Settings: KPI targets tab (audited), read-only network info tab.
- Deployment: Caddy HTTPS (private CA), certificate installer pack + setup page, WinSW services, firewall, health check, network diagnostic, backup/restore scripts, SQLite->PostgreSQL migration tool, two PDF guides.
- Production Streamlit config (no file watcher, no stack traces to users).
- Unchanged: all modules, permissions, audit log, workflows, data. No schema changes.

# Hotel Task System v24 - LAN deployment (host PC)

Status legend: **[tested]** = covered by automated tests in the build environment; **[needs host test]** = written carefully but can only be verified on the Windows host.

## Quick start on one PC (no services needed)
`Start_Hotel_Task_System.bat` works straight away: if the Windows services are not installed it starts the application in **local mode** (http://127.0.0.1:8501, this PC only) and opens the browser. `Stop_Hotel_Task_System.bat` stops it. Upgrading? Copy your old `data` folder and `.env` into this folder first - a new folder starts with an empty database.

## LAN + HTTPS mode - one-time setup (administrator, host PC)
1. Copy this folder to `C:\HotelTask` (keep your existing `data\` folder and `.env` when upgrading - they are never overwritten).
2. `Install_Dependencies.bat` - creates `.venv`, installs packages, downloads Caddy + WinSW and shows their SHA-256 hashes (compare with the official pages). **[needs host test]**
3. Edit `deploy\deploy.env` (hostname, IP, LAN range). Give the host a static IP / DHCP reservation and add DNS `tasks.hotel.internal -> 192.168.1.100` (prefer a name in your organisation's managed internal domain over `.local`).
4. `Install_Windows_Services.bat` - installs `HotelTask-App` and `HotelTask-Caddy` (auto-start, restart on failure) and a 02:00 daily backup task. **[needs host test]**
5. `powershell -ExecutionPolicy Bypass -File deploy\Export_CA_Package.ps1` - builds the certificate package, prints the fingerprint to give staff. **[needs host test]**
6. `Configure_Firewall.bat` - LAN-only 80/443; app port and PostgreSQL blocked. **[needs host test]**
7. `Start_Hotel_Task_System.bat` - checks everything, starts, waits for readiness, verifies HTTPS, opens the URL.

## Client PCs
Open `http://<hostname>/setup` -> installer package -> `Install_Certificate.bat` as administrator (or deploy by Group Policy). See `Certificate_Installation_Guide.pdf`.

## Moving from SQLite to PostgreSQL (recommended for many simultaneous users)
Install PostgreSQL on the host (`listen_addresses='localhost'`), create an empty database and user, then
`python -m scripts.migrate_sqlite_to_postgres --pg "postgresql+psycopg2://user:pw@localhost:5432/hotel_ops" --dry-run`, stop the service, run it without `--dry-run`, set `DATABASE_URL` in `.env`. The SQLite file is never modified (rollback = switch `DATABASE_URL` back). **[needs host test - rehearse on a copy]** The dry-run check is **[tested]** on your real database.
Alembic was deliberately not introduced: the application already has its own versioned migration runner (`schema_migrations`) and uses SQLAlchemy Core with raw SQL, so Alembic would duplicate it.

## Daily operation
`Check_System_Health.bat`, `Backup_Database.bat`, `Restore_Database.bat`, `Network_Diagnostic.bat` (`--host` on the server also proves 8501/5432 are not exposed).

## Rollback of this upgrade
Restore the pre-upgrade source archive and `maintenance_PRE-UPGRADE.db` (see `phase2_backup\ROLLBACK.md`).

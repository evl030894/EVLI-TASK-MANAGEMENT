"""Central configuration. Values come from environment variables or a .env file."""
import os
import tempfile
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent


def _load_dotenv() -> None:
    env_file = BASE_DIR / ".env"
    if not env_file.exists():
        return
    for line in env_file.read_text(encoding="utf-8").splitlines():
        line = line.strip()
        if not line or line.startswith("#") or "=" not in line:
            continue
        key, value = line.split("=", 1)
        os.environ.setdefault(key.strip(), value.strip().strip('"').strip("'"))


_load_dotenv()

APP_TITLE = os.getenv("APP_TITLE", "HOTEL OPERATIONS & MAINTENANCE MANAGEMENT SYSTEM")
APP_SUBTITLE = os.getenv("APP_SUBTITLE", "ENGINEERING | TASK | IT ASSISTANCE").replace("POMEC", "ENGINEERING")   # older .env files still say POMEC
DEFAULT_HOTEL_NAME = os.getenv("HOTEL_NAME", "Hotel")

DATA_DIR = Path(os.getenv("DATA_DIR", BASE_DIR / "data")).resolve()
BACKUP_DIR = DATA_DIR / "backups"
IMPORT_DIR = DATA_DIR / "imports"
EXPORT_DIR = DATA_DIR / "exports"
ASSETS_DIR = BASE_DIR / "assets"

# DATABASE_URL examples
#   sqlite:///data/maintenance.db   (single computer)
#   postgresql+psycopg2://user:pass@localhost:5432/hotel_ops   (LAN, multi-user)
DATABASE_URL = os.getenv("DATABASE_URL", f"sqlite:///{(DATA_DIR / 'maintenance.db').as_posix()}")

HOST = os.getenv("APP_HOST", "127.0.0.1")   # use 0.0.0.0 to serve the LAN
PORT = int(os.getenv("APP_PORT", "8501"))
TIMEZONE = "Asia/Manila"

SESSION_IDLE_MINUTES = int(os.getenv("SESSION_IDLE_MINUTES", "30"))
MAX_FAILED_LOGINS = int(os.getenv("MAX_FAILED_LOGINS", "5"))
LOCKOUT_MINUTES = int(os.getenv("LOCKOUT_MINUTES", "15"))
MIN_PASSWORD_LENGTH = 10

PG_BIN_DIR = os.getenv("PG_BIN_DIR", "")  # folder containing pg_dump / pg_restore

LOG_DIR = DATA_DIR / "logs"
ATTACH_DIR = DATA_DIR / "attachments"           # V26 task attachments (back this folder up together with the database)


def ensure_dirs() -> None:
    """Create data folders. Refuses to place the database in a temp directory."""
    if DATABASE_URL.startswith("sqlite"):
        tmp = Path(tempfile.gettempdir()).resolve()
        try:
            DATA_DIR.relative_to(tmp)
        except ValueError:
            pass
        else:
            if not os.getenv("ALLOW_TEMP_DATA_DIR"):
                raise RuntimeError(f"DATA_DIR {DATA_DIR} is inside the temp directory; choose a permanent folder.")
    for d in (DATA_DIR, BACKUP_DIR, IMPORT_DIR, EXPORT_DIR, LOG_DIR, ATTACH_DIR):
        d.mkdir(parents=True, exist_ok=True)

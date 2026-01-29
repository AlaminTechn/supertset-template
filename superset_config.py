"""
Superset Configuration File
"""
import os
from datetime import timedelta
from celery.schedules import crontab

# =============================================================================
# GENERAL CONFIGURATION
# =============================================================================

# Flask App Builder configuration
ROW_LIMIT = 5000
SECRET_KEY = os.environ.get("SECRET_KEY", "your_super_secret_key_change_in_production")

# Superset webserver configuration
SUPERSET_WEBSERVER_PORT = 8088
SUPERSET_WEBSERVER_TIMEOUT = int(os.environ.get("SUPERSET_WEBSERVER_TIMEOUT", 120))

# =============================================================================
# DATABASE CONFIGURATION
# =============================================================================

# The SQLAlchemy connection string to your metadata database
SQLALCHEMY_DATABASE_URI = os.environ.get(
    "SQLALCHEMY_DATABASE_URI",
    f"postgresql+psycopg2://{os.environ.get('DATABASE_USER', 'superset')}:"
    f"{os.environ.get('DATABASE_PASSWORD', 'superset')}@"
    f"{os.environ.get('DATABASE_HOST', 'superset-db')}:"
    f"{os.environ.get('DATABASE_PORT', '5432')}/"
    f"{os.environ.get('DATABASE_DB', 'superset')}"
)

# =============================================================================
# REDIS / CACHE CONFIGURATION
# =============================================================================

REDIS_HOST = os.environ.get("REDIS_HOST", "superset-cache")
REDIS_PORT = os.environ.get("REDIS_PORT", "6379")
REDIS_CELERY_DB = os.environ.get("REDIS_CELERY_DB", "0")
REDIS_RESULTS_DB = os.environ.get("REDIS_RESULTS_DB", "1")

# Cache configuration
CACHE_CONFIG = {
    "CACHE_TYPE": "RedisCache",
    "CACHE_DEFAULT_TIMEOUT": 300,
    "CACHE_KEY_PREFIX": "superset_",
    "CACHE_REDIS_HOST": REDIS_HOST,
    "CACHE_REDIS_PORT": REDIS_PORT,
    "CACHE_REDIS_DB": REDIS_RESULTS_DB,
}

DATA_CACHE_CONFIG = CACHE_CONFIG

FILTER_STATE_CACHE_CONFIG = {
    "CACHE_TYPE": "RedisCache",
    "CACHE_DEFAULT_TIMEOUT": 86400,
    "CACHE_KEY_PREFIX": "superset_filter_",
    "CACHE_REDIS_HOST": REDIS_HOST,
    "CACHE_REDIS_PORT": REDIS_PORT,
    "CACHE_REDIS_DB": REDIS_RESULTS_DB,
}

EXPLORE_FORM_DATA_CACHE_CONFIG = {
    "CACHE_TYPE": "RedisCache",
    "CACHE_DEFAULT_TIMEOUT": 86400,
    "CACHE_KEY_PREFIX": "superset_explore_",
    "CACHE_REDIS_HOST": REDIS_HOST,
    "CACHE_REDIS_PORT": REDIS_PORT,
    "CACHE_REDIS_DB": REDIS_RESULTS_DB,
}

# =============================================================================
# CELERY CONFIGURATION
# =============================================================================

class CeleryConfig:
    broker_url = os.environ.get("CELERY_BROKER_URL", f"redis://{REDIS_HOST}:{REDIS_PORT}/{REDIS_CELERY_DB}")
    result_backend = os.environ.get("CELERY_RESULT_BACKEND", f"redis://{REDIS_HOST}:{REDIS_PORT}/{REDIS_RESULTS_DB}")
    worker_prefetch_multiplier = 1
    task_acks_late = False
    beat_schedule = {
        "reports.scheduler": {
            "task": "reports.scheduler",
            "schedule": crontab(minute="*", hour="*"),
        },
        "reports.prune_log": {
            "task": "reports.prune_log",
            "schedule": crontab(minute=10, hour=0),
        },
    }

CELERY_CONFIG = CeleryConfig

# =============================================================================
# FEATURE FLAGS
# =============================================================================

FEATURE_FLAGS = {
    "DASHBOARD_NATIVE_FILTERS": True,
    "DASHBOARD_CROSS_FILTERS": True,
    "DASHBOARD_NATIVE_FILTERS_SET": True,
    "ENABLE_TEMPLATE_PROCESSING": True,
    "EMBEDDED_SUPERSET": True,
    "ENABLE_TEMPLATE_REMOVE_FILTERS": True,
    "ALERT_REPORTS": True,
    "DASHBOARD_RBAC": True,
    "ENABLE_EXPLORE_DRAG_AND_DROP": True,
    "DATAPANEL_CLOSED_BY_DEFAULT": False,
}

# =============================================================================
# SECURITY CONFIGURATION
# =============================================================================

# Enable CORS
ENABLE_CORS = True
CORS_OPTIONS = {
    "supports_credentials": True,
    "allow_headers": ["*"],
    "resources": ["*"],
    "origins": ["*"],
}

# Enable proxy fix (when behind a reverse proxy like nginx)
ENABLE_PROXY_FIX = os.environ.get("ENABLE_PROXY_FIX", "true").lower() == "true"

# CSRF settings
WTF_CSRF_ENABLED = True
WTF_CSRF_EXEMPT_LIST = []
WTF_CSRF_TIME_LIMIT = 60 * 60 * 24 * 365

# Session configuration
SESSION_COOKIE_SAMESITE = "Lax"
SESSION_COOKIE_SECURE = False
SESSION_COOKIE_HTTPONLY = True

# =============================================================================
# SQL LAB CONFIGURATION
# =============================================================================

# Maximum number of rows returned from a database query
SQL_MAX_ROW = 100000

# Default row limit for SQL Lab queries
DEFAULT_SQLLAB_LIMIT = 1000

# Timeout for SQL Lab queries
SQLLAB_TIMEOUT = 300

# Allow SQL Lab to run async queries
SQLLAB_ASYNC_TIME_LIMIT_SEC = 60 * 60 * 6

# =============================================================================
# UPLOAD / EXPORT CONFIGURATION
# =============================================================================

# CSV Upload configuration
CSV_EXTENSIONS = {"csv", "tsv", "txt"}
EXCEL_EXTENSIONS = {"xls", "xlsx"}
COLUMNAR_EXTENSIONS = {"parquet", "zip"}
ALLOWED_EXTENSIONS = {*CSV_EXTENSIONS, *EXCEL_EXTENSIONS, *COLUMNAR_EXTENSIONS}

# Maximum file size for uploads (100MB)
MAX_CONTENT_LENGTH = 100 * 1024 * 1024

# =============================================================================
# ALERTING & REPORTING
# =============================================================================

ALERT_REPORTS_NOTIFICATION_DRY_RUN = True
WEBDRIVER_BASEURL = "http://superset:8088/"
WEBDRIVER_BASEURL_USER_FRIENDLY = WEBDRIVER_BASEURL

# =============================================================================
# MISC CONFIGURATION
# =============================================================================

# Default language
BABEL_DEFAULT_LOCALE = "en"

# Your application default translation path
BABEL_DEFAULT_FOLDER = "superset/translations"

# The supported languages
LANGUAGES = {
    "en": {"flag": "us", "name": "English"},
}

# The default user self registration role
AUTH_USER_REGISTRATION_ROLE = "Public"

# Don't load examples
SUPERSET_LOAD_EXAMPLES = os.environ.get("SUPERSET_LOAD_EXAMPLES", "no").lower() == "yes"

# Mapbox API key
MAPBOX_API_KEY = os.environ.get("MAPBOX_API_KEY", "")

# Log level
LOG_LEVEL = "INFO"

# Apache Superset Docker Setup

A production-ready Docker Compose setup for Apache Superset with PostgreSQL, Redis, and Celery workers.

## Table of Contents

- [Features](#features)
- [Prerequisites](#prerequisites)
- [Quick Start](#quick-start)
- [Project Structure](#project-structure)
- [Configuration](#configuration)
- [Usage](#usage)
- [Connecting to TimescaleDB](#connecting-to-timescaledb)
- [Services](#services)
- [Customization](#customization)
- [Troubleshooting](#troubleshooting)
- [Maintenance](#maintenance)

## Features

- Apache Superset (latest version)
- PostgreSQL 15 for metadata storage
- Redis 7 for caching and Celery broker
- Celery workers for async queries and scheduled tasks
- Celery Beat for scheduled reports/alerts
- Production-ready configuration
- Easy setup scripts

## Prerequisites

- Docker (20.10+)
- Docker Compose (2.0+)
- At least 4GB RAM available for Docker
- Ports 8088 available (or configure different port)

## Quick Start

### 1. Clone and Setup

```bash
# Navigate to project directory
cd BTRC

# Run installation script
./install.sh
```

### 2. Start Superset

```bash
./start.sh
```

### 3. Access Superset

Open your browser and navigate to:

```
http://localhost:8088
```

**Default Credentials:**
- Username: `admin`
- Password: `admin`

> **Important:** Change the admin password after first login!

## Project Structure

```
BTRC/
├── docker-compose.yml      # Docker Compose configuration
├── superset_config.py      # Superset Python configuration
├── requirements.txt        # Additional Python dependencies
├── .env                    # Environment variables (git-ignored)
├── .env.example            # Environment template
├── .gitignore              # Git ignore rules
├── Makefile                # Make commands for convenience
├── install.sh              # One-time installation script
├── start.sh                # Start all services
├── stop.sh                 # Stop all services
├── restart.sh              # Restart services
├── README.md               # This file
└── superset/
    └── bootstrap-superset.sh   # Database initialization script
```

## Configuration

### Environment Variables

All configuration is done through the `.env` file. Key variables:

| Variable | Description | Default |
|----------|-------------|---------|
| `SECRET_KEY` | Flask secret key (change in production!) | auto-generated |
| `SUPERSET_PORT` | Web UI port | `8088` |
| `SUPERSET_ADMIN_USERNAME` | Admin username | `admin` |
| `SUPERSET_ADMIN_PASSWORD` | Admin password | `admin` |
| `POSTGRES_PASSWORD` | Metadata DB password | `superset` |
| `TIMESCALEDB_HOST` | External TimescaleDB host | `timescaledb` |
| `TIMESCALEDB_PORT` | External TimescaleDB port | `5432` |
| `TIMESCALEDB_USER` | TimescaleDB username | - |
| `TIMESCALEDB_PASSWORD` | TimescaleDB password | - |
| `TIMESCALEDB_DATABASE` | TimescaleDB database name | - |

### Generate Secret Key

For production, generate a secure secret key:

```bash
openssl rand -base64 42
```

### Superset Configuration

Advanced Superset settings are in `superset_config.py`:

- Feature flags
- Cache settings
- SQL Lab configuration
- Security settings
- Celery configuration

## Usage

### Using Shell Scripts

```bash
# Install (first time only)
./install.sh

# Start all services
./start.sh

# Stop all services
./stop.sh

# Stop and remove all data
./stop.sh -v

# Restart all services
./restart.sh

# Restart specific service
./restart.sh -s superset
```

### Using Make Commands

```bash
make up          # Start all services
make down        # Stop all services
make restart     # Restart all services
make logs        # View all logs (follow mode)
make logs-app    # View only Superset app logs
make status      # Show service status
make shell       # Open shell in Superset container
make clean       # Remove all containers, volumes, images
make db-upgrade  # Run database migrations
```

### Using Docker Compose Directly

```bash
# Start in foreground
docker compose up

# Start in background
docker compose up -d

# Stop
docker compose down

# View logs
docker compose logs -f

# View specific service logs
docker compose logs -f superset

# Execute command in container
docker compose exec superset superset fab list-users
```

## Connecting to TimescaleDB

Since TimescaleDB runs in a separate container, you need to:

### 1. Ensure Network Connectivity

**Option A:** Add TimescaleDB to the same network in its docker-compose:

```yaml
services:
  timescaledb:
    # ... your config
    networks:
      - superset-network

networks:
  superset-network:
    external: true
```

**Option B:** Use an external network both containers share.

### 2. Add Database Connection in Superset

1. Log in to Superset
2. Go to **Settings** → **Database Connections**
3. Click **+ Database**
4. Select **PostgreSQL**
5. Enter connection string:

```
postgresql+psycopg2://username:password@timescaledb:5432/database_name
```

Or use the SQLAlchemy URI format:

```
postgresql+psycopg2://${TIMESCALEDB_USER}:${TIMESCALEDB_PASSWORD}@${TIMESCALEDB_HOST}:${TIMESCALEDB_PORT}/${TIMESCALEDB_DATABASE}
```

### 3. Test Connection

Click **Test Connection** before saving to verify connectivity.

## Services

| Service | Container Name | Description | Port |
|---------|---------------|-------------|------|
| superset | superset_app | Main web application | 8088 |
| superset-db | superset_db | PostgreSQL metadata database | 5432 (internal) |
| superset-cache | superset_cache | Redis cache & message broker | 6379 (internal) |
| superset-worker | superset_worker | Celery worker for async tasks | - |
| superset-worker-beat | superset_worker_beat | Celery beat scheduler | - |
| superset-init | superset_init | One-time initialization | - |

## Customization

### Adding Database Drivers

Edit `requirements.txt` and uncomment or add the drivers you need:

```txt
# MySQL
mysqlclient>=2.2.0

# SQL Server
pymssql>=2.2.8

# ClickHouse
clickhouse-connect>=0.6.0
```

Then rebuild:

```bash
docker compose build --no-cache superset
docker compose up -d
```

### Custom Superset Image

Create a `Dockerfile`:

```dockerfile
FROM apache/superset:latest

# Install additional dependencies
COPY requirements.txt /app/
RUN pip install -r /app/requirements.txt

# Copy custom config
COPY superset_config.py /app/pythonpath/
```

Update `docker-compose.yml`:

```yaml
x-superset-image: &superset-image
  build:
    context: .
    dockerfile: Dockerfile
```

### Enabling Features

Edit `superset_config.py` and modify `FEATURE_FLAGS`:

```python
FEATURE_FLAGS = {
    "DASHBOARD_NATIVE_FILTERS": True,
    "ALERT_REPORTS": True,
    # Add more flags...
}
```

## Troubleshooting

### Container Won't Start

Check logs:
```bash
docker compose logs superset
docker compose logs superset-db
```

### Database Connection Issues

```bash
# Check if database is running
docker compose ps superset-db

# Check database logs
docker compose logs superset-db

# Test connection manually
docker compose exec superset-db psql -U superset -d superset
```

### Redis Connection Issues

```bash
# Check Redis status
docker compose exec superset-cache redis-cli ping
```

### Permission Denied Errors

```bash
# Fix script permissions
chmod +x *.sh superset/*.sh
```

### Reset Everything

```bash
# Stop and remove all data
./stop.sh -v

# Or using make
make clean

# Reinstall
./install.sh
```

### Out of Memory

Increase Docker memory limit or reduce workers in `docker-compose.yml`:

```yaml
superset-worker:
  command: celery --app=superset.tasks.celery_app:app worker -c 2  # Reduce from 4
```

## Maintenance

### Backup Database

```bash
docker compose exec superset-db pg_dump -U superset superset > backup.sql
```

### Restore Database

```bash
cat backup.sql | docker compose exec -T superset-db psql -U superset superset
```

### Update Superset

```bash
# Pull latest image
docker compose pull

# Restart with new image
docker compose up -d

# Run migrations
docker compose exec superset superset db upgrade
```

### Export Dashboards

```bash
docker compose exec superset superset export-dashboards -f /tmp/dashboards.zip
docker compose cp superset:/tmp/dashboards.zip ./dashboards.zip
```

### Import Dashboards

```bash
docker compose cp ./dashboards.zip superset:/tmp/dashboards.zip
docker compose exec superset superset import-dashboards -p /tmp/dashboards.zip
```

### View Logs

```bash
# All services
docker compose logs -f

# Specific service
docker compose logs -f superset

# Last 100 lines
docker compose logs --tail=100 superset
```

## Security Considerations

For production deployments:

1. **Change all default passwords** in `.env`
2. **Generate a strong SECRET_KEY**: `openssl rand -base64 42`
3. **Enable HTTPS** using a reverse proxy (nginx, traefik)
4. **Restrict network access** to necessary ports only
5. **Regular backups** of the metadata database
6. **Keep images updated** for security patches

## License

Apache Superset is licensed under the Apache License 2.0.

## Resources

- [Apache Superset Documentation](https://superset.apache.org/docs/intro)
- [Superset GitHub Repository](https://github.com/apache/superset)
- [Docker Compose Documentation](https://docs.docker.com/compose/)
# supertset-template

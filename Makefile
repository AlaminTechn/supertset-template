# =============================================================================
# Superset Docker Management
# =============================================================================

.PHONY: help build up down restart logs clean init status shell

# Default target
help:
	@echo "Superset Docker Management Commands:"
	@echo "  make up        - Start all services"
	@echo "  make down      - Stop all services"
	@echo "  make restart   - Restart all services"
	@echo "  make logs      - View logs (follow mode)"
	@echo "  make logs-app  - View only superset app logs"
	@echo "  make status    - Show status of all services"
	@echo "  make shell     - Open shell in superset container"
	@echo "  make clean     - Stop and remove all containers, volumes, and images"
	@echo "  make init      - Initialize/reinitialize superset (run migrations, create admin)"
	@echo "  make build     - Build/rebuild containers"

# Start all services
up:
	docker compose up -d
	@echo "Superset is starting at http://localhost:8088"

# Stop all services
down:
	docker compose down

# Restart all services
restart:
	docker compose down
	docker compose up -d

# View logs
logs:
	docker compose logs -f

logs-app:
	docker compose logs -f superset

# Show status
status:
	docker compose ps

# Open shell in superset container
shell:
	docker compose exec superset bash

# Clean everything
clean:
	docker compose down -v --rmi local
	@echo "All containers, volumes, and local images removed"

# Initialize superset
init:
	docker compose up superset-init

# Build containers
build:
	docker compose build

# Database operations
db-upgrade:
	docker compose exec superset superset db upgrade

# Create new admin user
create-admin:
	docker compose exec superset superset fab create-admin

# Export dashboards
export-dashboards:
	docker compose exec superset superset export-dashboards

# Import dashboards
import-dashboards:
	@read -p "Enter dashboard file path: " path; \
	docker compose exec superset superset import-dashboards -p $$path

#!/bin/bash
# =============================================================================
# Superset Restart Script
# Restarts all Superset services
# =============================================================================

echo "=========================================="
echo "  Restarting Apache Superset"
echo "=========================================="

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Parse arguments
SERVICE=""

while [[ "$#" -gt 0 ]]; do
    case $1 in
        -s|--service)
            SERVICE="$2"
            shift
            ;;
        -h|--help)
            echo "Usage: ./restart.sh [OPTIONS]"
            echo ""
            echo "Options:"
            echo "  -s, --service NAME   Restart specific service (superset, superset-worker, etc.)"
            echo "  -h, --help           Show this help message"
            echo ""
            echo "Available services:"
            echo "  superset, superset-db, superset-cache, superset-worker, superset-worker-beat"
            exit 0
            ;;
        *) echo "Unknown parameter: $1"; exit 1 ;;
    esac
    shift
done

if [ -n "$SERVICE" ]; then
    echo -e "${YELLOW}Restarting $SERVICE...${NC}"
    docker compose restart "$SERVICE"
    echo -e "${GREEN}✓ $SERVICE restarted${NC}"
else
    echo -e "${YELLOW}Restarting all services...${NC}"
    docker compose restart
    echo -e "${GREEN}✓ All services restarted${NC}"
fi

# Show status
echo -e "\n${YELLOW}Service Status:${NC}"
docker compose ps

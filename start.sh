#!/bin/bash
# =============================================================================
# Superset Start Script
# Starts all Superset services
# =============================================================================

set -e

echo "=========================================="
echo "  Starting Apache Superset"
echo "=========================================="

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Check if .env exists
if [ ! -f .env ]; then
    echo -e "${YELLOW}Warning: .env file not found. Run ./install.sh first.${NC}"
    exit 1
fi

# Start services
echo -e "\n${YELLOW}Starting services...${NC}"
docker compose up -d

# Wait for health checks
echo -e "\n${YELLOW}Waiting for services to be healthy...${NC}"
sleep 5

# Check status
echo -e "\n${YELLOW}Service Status:${NC}"
docker compose ps

# Get the port from .env or use default
SUPERSET_PORT=$(grep -E "^SUPERSET_PORT=" .env 2>/dev/null | cut -d'=' -f2 || echo "8088")
SUPERSET_PORT=${SUPERSET_PORT:-8088}

echo -e "\n${GREEN}=========================================="
echo "  Superset is starting!"
echo "==========================================${NC}"
echo ""
echo "Access Superset at: http://localhost:${SUPERSET_PORT}"
echo ""
echo "Useful commands:"
echo "  View logs:     docker compose logs -f"
echo "  Stop:          ./stop.sh or make down"
echo "  Restart:       docker compose restart"
echo "  Shell access:  docker compose exec superset bash"
echo ""
echo -e "${YELLOW}Note: It may take a minute for Superset to fully start.${NC}"

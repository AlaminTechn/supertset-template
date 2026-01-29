#!/bin/bash
# =============================================================================
# Superset Stop Script
# Stops all Superset services
# =============================================================================

echo "=========================================="
echo "  Stopping Apache Superset"
echo "=========================================="

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Parse arguments
REMOVE_VOLUMES=false

while [[ "$#" -gt 0 ]]; do
    case $1 in
        -v|--volumes) REMOVE_VOLUMES=true ;;
        -h|--help)
            echo "Usage: ./stop.sh [OPTIONS]"
            echo ""
            echo "Options:"
            echo "  -v, --volumes   Remove volumes (deletes all data)"
            echo "  -h, --help      Show this help message"
            exit 0
            ;;
        *) echo "Unknown parameter: $1"; exit 1 ;;
    esac
    shift
done

if [ "$REMOVE_VOLUMES" = true ]; then
    echo -e "${YELLOW}Stopping services and removing volumes...${NC}"
    docker compose down -v
    echo -e "${GREEN}✓ All services stopped and volumes removed${NC}"
else
    echo -e "${YELLOW}Stopping services...${NC}"
    docker compose down
    echo -e "${GREEN}✓ All services stopped${NC}"
fi

echo ""
echo "To start again, run: ./start.sh"

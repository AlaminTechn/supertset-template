#!/bin/bash
# =============================================================================
# Superset Installation Script
# Run this once to set up the environment
# =============================================================================

set -e

echo "=========================================="
echo "  Apache Superset Installation Script"
echo "=========================================="

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if Docker is installed
echo -e "\n${YELLOW}Checking prerequisites...${NC}"

if ! command -v docker &> /dev/null; then
    echo -e "${RED}Docker is not installed. Please install Docker first.${NC}"
    echo "Visit: https://docs.docker.com/get-docker/"
    exit 1
fi
echo -e "${GREEN}✓ Docker is installed${NC}"

if ! command -v docker compose &> /dev/null; then
    echo -e "${RED}Docker Compose is not installed. Please install Docker Compose first.${NC}"
    echo "Visit: https://docs.docker.com/compose/install/"
    exit 1
fi
echo -e "${GREEN}✓ Docker Compose is installed${NC}"

# Check if Docker daemon is running
if ! docker info &> /dev/null; then
    echo -e "${RED}Docker daemon is not running. Please start Docker first.${NC}"
    exit 1
fi
echo -e "${GREEN}✓ Docker daemon is running${NC}"

# Create .env file if it doesn't exist
echo -e "\n${YELLOW}Setting up environment...${NC}"

if [ ! -f .env ]; then
    if [ -f .env.example ]; then
        cp .env.example .env
        echo -e "${GREEN}✓ Created .env file from .env.example${NC}"

        # Generate a random secret key
        SECRET_KEY=$(openssl rand -base64 42 2>/dev/null || head -c 42 /dev/urandom | base64)
        if [[ "$OSTYPE" == "darwin"* ]]; then
            sed -i '' "s/your_super_secret_key_change_in_production_min_42_chars/$SECRET_KEY/" .env
        else
            sed -i "s/your_super_secret_key_change_in_production_min_42_chars/$SECRET_KEY/" .env
        fi
        echo -e "${GREEN}✓ Generated random SECRET_KEY${NC}"
    else
        echo -e "${RED}No .env.example file found!${NC}"
        exit 1
    fi
else
    echo -e "${YELLOW}⚠ .env file already exists, skipping...${NC}"
fi

# Create necessary directories
echo -e "\n${YELLOW}Creating directories...${NC}"
mkdir -p superset
echo -e "${GREEN}✓ Created superset directory${NC}"

# Make scripts executable
chmod +x start.sh stop.sh 2>/dev/null || true
chmod +x superset/*.sh 2>/dev/null || true
echo -e "${GREEN}✓ Made scripts executable${NC}"

# Pull Docker images
echo -e "\n${YELLOW}Pulling Docker images (this may take a while)...${NC}"
docker compose pull

echo -e "${GREEN}✓ Docker images pulled successfully${NC}"

# Initialize Superset
echo -e "\n${YELLOW}Initializing Superset...${NC}"
echo "This will start the database, run migrations, and create the admin user."

docker compose up -d superset-db superset-cache

echo "Waiting for database to be ready..."
sleep 10

docker compose up superset-init

echo -e "\n${GREEN}=========================================="
echo "  Installation Complete!"
echo "==========================================${NC}"
echo ""
echo "To start Superset, run:"
echo -e "  ${YELLOW}./start.sh${NC}  or  ${YELLOW}make up${NC}"
echo ""
echo "Access Superset at: http://localhost:8088"
echo ""
echo "Default credentials:"
echo "  Username: admin"
echo "  Password: admin"
echo ""
echo -e "${RED}IMPORTANT: Change the admin password after first login!${NC}"
echo ""
echo "To connect to your TimescaleDB, add a new database connection"
echo "in Superset with the connection string from your .env file."

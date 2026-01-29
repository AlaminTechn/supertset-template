#!/bin/bash
set -e

# =============================================================================
# Superset Bootstrap Script
# This script handles initial setup and database migrations
# =============================================================================

echo "Starting Superset bootstrap..."

# Wait for database to be ready
echo "Waiting for database..."
while ! nc -z ${DATABASE_HOST:-superset-db} ${DATABASE_PORT:-5432}; do
  sleep 1
done
echo "Database is ready!"

# Wait for Redis to be ready
echo "Waiting for Redis..."
while ! nc -z ${REDIS_HOST:-superset-cache} ${REDIS_PORT:-6379}; do
  sleep 1
done
echo "Redis is ready!"

# Initialize the database
echo "Running database migrations..."
superset db upgrade

# Create admin user if it doesn't exist
echo "Creating admin user..."
superset fab create-admin \
    --username "${SUPERSET_ADMIN_USERNAME:-admin}" \
    --firstname "${SUPERSET_ADMIN_FIRSTNAME:-Admin}" \
    --lastname "${SUPERSET_ADMIN_LASTNAME:-User}" \
    --email "${SUPERSET_ADMIN_EMAIL:-admin@superset.local}" \
    --password "${SUPERSET_ADMIN_PASSWORD:-admin}" \
    || true

# Initialize Superset
echo "Initializing Superset..."
superset init

# Load examples if requested
if [ "${SUPERSET_LOAD_EXAMPLES:-no}" = "yes" ]; then
    echo "Loading example data..."
    superset load_examples
fi

echo "Superset bootstrap complete!"

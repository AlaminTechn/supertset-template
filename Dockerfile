FROM apache/superset:latest

USER root

# Install build dependencies for psycopg2
RUN apt-get update && apt-get install -y \
    libpq-dev \
    gcc \
    python3-dev \
    && rm -rf /var/lib/apt/lists/*

# Copy and install requirements into the virtual environment using uv
COPY requirements.txt /app/requirements.txt
RUN uv pip install --no-cache -r /app/requirements.txt

USER superset

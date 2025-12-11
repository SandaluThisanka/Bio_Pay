#!/bin/bash
# BioPay Payment Service - Database Reset Script (Linux/Mac)
# This script will drop and recreate the database

echo "========================================"
echo "BioPay Database Reset Script"
echo "========================================"
echo ""

# Database Configuration (matches application.yml defaults)
DB_HOST="${DB_HOST:-localhost}"
DB_PORT="${DB_PORT:-5432}"
DB_NAME="${DB_NAME:-biopay_payment}"
DB_USERNAME="${DB_USERNAME:-postgres}"
DB_PASSWORD="${DB_PASSWORD:-1234}"

echo "Database Configuration:"
echo "  Host: $DB_HOST"
echo "  Port: $DB_PORT"
echo "  Database: $DB_NAME"
echo "  Username: $DB_USERNAME"
echo ""

# Confirm action
read -p "WARNING: This will delete ALL data in '$DB_NAME'. Continue? (yes/no): " confirmation
if [ "$confirmation" != "yes" ]; then
    echo "Operation cancelled."
    exit 0
fi

echo ""

# Check if psql is available
echo "Checking prerequisites..."
if ! command -v psql &> /dev/null; then
    echo "  ✗ Error: 'psql' command not found"
    echo ""
    echo "PostgreSQL client tools are not installed or not in PATH."
    echo "Please install PostgreSQL client."
    echo ""
    echo "Installation commands:"
    echo "  Ubuntu/Debian: sudo apt-get install postgresql-client"
    echo "  CentOS/RHEL:   sudo yum install postgresql"
    echo "  macOS:         brew install postgresql"
    echo ""
    exit 1
fi
echo "  ✓ PostgreSQL client found: $(which psql)"

# Test PostgreSQL connection
echo "  Testing database connection..."
export PGPASSWORD="$DB_PASSWORD"
if psql -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USERNAME" -d postgres -c "SELECT 1;" &> /dev/null; then
    echo "  ✓ Database connection successful"
else
    echo "  ✗ Error: Cannot connect to PostgreSQL"
    echo ""
    echo "Connection failed with the following details:"
    echo "  Host: $DB_HOST"
    echo "  Port: $DB_PORT"
    echo "  Username: $DB_USERNAME"
    echo ""
    echo "Possible causes:"
    echo "  1. PostgreSQL service is not running"
    echo "     → Check: systemctl status postgresql (Linux)"
    echo "  2. Incorrect password"
    echo "     → Set: export DB_PASSWORD='your_password'"
    echo "  3. Wrong host or port"
    echo "     → Check PostgreSQL is listening on $DB_HOST:$DB_PORT"
    echo "  4. PostgreSQL not configured to accept connections"
    echo "     → Check pg_hba.conf for authentication settings"
    echo ""
    unset PGPASSWORD
    exit 1
fi

echo ""
echo "Starting database reset..."
echo ""

# Step 1: Terminate existing connections
echo "[1/4] Terminating existing connections..."
# Step 1: Terminate existing connections
echo "[1/4] Terminating existing connections..."
if psql -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USERNAME" -d postgres -c \
"SELECT pg_terminate_backend(pg_stat_activity.pid)
FROM pg_stat_activity
WHERE pg_stat_activity.datname = '$DB_NAME'
  AND pid <> pg_backend_pid();" &> /dev/null; then
    echo "  ✓ Connections terminated"
else
    echo "  ⚠ Warning: Could not terminate connections (database may not exist yet)"
fi

# Step 2: Drop database if exists
echo "[2/4] Dropping database '$DB_NAME'..."
DROP_OUTPUT=$(psql -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USERNAME" -d postgres -c \
"DROP DATABASE IF EXISTS $DB_NAME;" 2>&1)

if [ $? -eq 0 ]; then
    echo "  ✓ Database dropped"
else
    echo "  ✗ Error: Failed to drop database"
    echo "  Error details: $DROP_OUTPUT"
    unset PGPASSWORD
    exit 1
fi

# Step 3: Create new database
echo "[3/4] Creating database '$DB_NAME'..."
CREATE_OUTPUT=$(psql -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USERNAME" -d postgres -c \
"CREATE DATABASE $DB_NAME;" 2>&1)

if [ $? -eq 0 ]; then
    echo "  ✓ Database created"
else
    echo "  ✗ Error: Failed to create database"
    echo "  Error details: $CREATE_OUTPUT"
    unset PGPASSWORD
    exit 1
fi

# Step 4: Grant privileges
echo "[4/4] Setting up permissions..."
GRANT_OUTPUT=$(psql -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USERNAME" -d postgres -c \
"GRANT ALL PRIVILEGES ON DATABASE $DB_NAME TO $DB_USERNAME;" 2>&1)

if [ $? -eq 0 ]; then
    echo "  ✓ Permissions configured"
else
    echo "  ⚠ Warning: Could not set permissions"
    echo "  Error details: $GRANT_OUTPUT"
fi

# Clear password
unset PGPASSWORD

echo ""
echo "========================================"
echo "Database reset completed successfully!"
echo "========================================"
echo ""
echo "Next steps:"
echo "1. Start the payment service: mvn spring-boot:run"
echo "2. Hibernate will automatically create tables (ddl-auto: update)"
echo "3. Register new users via /api/v1/users/register endpoint"
echo ""

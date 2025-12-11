# BioPay Payment Service - Database Reset Script
# This script will drop and recreate the database

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "BioPay Database Reset Script" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Database Configuration (matches application.yml defaults)
$DB_HOST = if ($env:DB_HOST) { $env:DB_HOST } else { "localhost" }
$DB_PORT = if ($env:DB_PORT) { $env:DB_PORT } else { "5432" }
$DB_NAME = if ($env:DB_NAME) { $env:DB_NAME } else { "biopay_payment" }
$DB_USERNAME = if ($env:DB_USERNAME) { $env:DB_USERNAME } else { "postgres" }
$DB_PASSWORD = if ($env:DB_PASSWORD) { $env:DB_PASSWORD } else { "1234" }

Write-Host "Database Configuration:" -ForegroundColor Yellow
Write-Host "  Host: $DB_HOST" -ForegroundColor Gray
Write-Host "  Port: $DB_PORT" -ForegroundColor Gray
Write-Host "  Database: $DB_NAME" -ForegroundColor Gray
Write-Host "  Username: $DB_USERNAME" -ForegroundColor Gray
Write-Host ""

# Confirm action
$confirmation = Read-Host "WARNING: This will delete ALL data in '$DB_NAME'. Continue? (yes/no)"
if ($confirmation -ne "yes") {
    Write-Host "Operation cancelled." -ForegroundColor Yellow
    exit 0
}

Write-Host ""

# Check if psql is available
Write-Host "Checking prerequisites..." -ForegroundColor Cyan
$psqlCommand = Get-Command psql -ErrorAction SilentlyContinue
if (-not $psqlCommand) {
    Write-Host "  ✗ Error: 'psql' command not found" -ForegroundColor Red
    Write-Host "" 
    Write-Host "PostgreSQL client tools are not installed or not in PATH." -ForegroundColor Yellow
    Write-Host "Please install PostgreSQL and add it to your PATH." -ForegroundColor Yellow
    Write-Host "" 
    Write-Host "Typical installation paths:" -ForegroundColor Gray
    Write-Host "  • C:\Program Files\PostgreSQL\16\bin" -ForegroundColor Gray
    Write-Host "  • C:\Program Files\PostgreSQL\15\bin" -ForegroundColor Gray
    Write-Host "" 
    Write-Host "To add to PATH temporarily, run:" -ForegroundColor Gray
    Write-Host '  $env:Path += ";C:\Program Files\PostgreSQL\16\bin"' -ForegroundColor DarkGray
    Write-Host ""
    exit 1
}
Write-Host "  ✓ PostgreSQL client found: $($psqlCommand.Source)" -ForegroundColor Green

# Test PostgreSQL connection
Write-Host "  Testing database connection..." -ForegroundColor Cyan
$env:PGPASSWORD = $DB_PASSWORD
$testConnection = psql -h $DB_HOST -p $DB_PORT -U $DB_USERNAME -d postgres -c "SELECT 1;" 2>&1
$connectionSuccess = $LASTEXITCODE -eq 0

if (-not $connectionSuccess) {
    Write-Host "  ✗ Error: Cannot connect to PostgreSQL" -ForegroundColor Red
    Write-Host ""
    Write-Host "Connection failed with the following details:" -ForegroundColor Yellow
    Write-Host "  Host: $DB_HOST" -ForegroundColor Gray
    Write-Host "  Port: $DB_PORT" -ForegroundColor Gray
    Write-Host "  Username: $DB_USERNAME" -ForegroundColor Gray
    Write-Host ""
    Write-Host "Possible causes:" -ForegroundColor Yellow
    Write-Host "  1. PostgreSQL service is not running" -ForegroundColor Gray
    Write-Host "     → Check: services.msc (Windows) or 'postgresql-x64-xx' service" -ForegroundColor DarkGray
    Write-Host "  2. Incorrect password" -ForegroundColor Gray
    Write-Host "     → Set: `$env:DB_PASSWORD='your_password'" -ForegroundColor DarkGray
    Write-Host "  3. Wrong host or port" -ForegroundColor Gray
    Write-Host "     → Check PostgreSQL is listening on $DB_HOST`:$DB_PORT" -ForegroundColor DarkGray
    Write-Host "  4. PostgreSQL not configured to accept connections" -ForegroundColor Gray
    Write-Host "     → Check pg_hba.conf for authentication settings" -ForegroundColor DarkGray
    Write-Host ""
    $env:PGPASSWORD = $null
    exit 1
}
Write-Host "  ✓ Database connection successful" -ForegroundColor Green

Write-Host ""
Write-Host "Starting database reset..." -ForegroundColor Green
Write-Host ""

# Step 1: Terminate existing connections
Write-Host "[1/4] Terminating existing connections..." -ForegroundColor Cyan
# Step 1: Terminate existing connections
Write-Host "[1/4] Terminating existing connections..." -ForegroundColor Cyan
$terminateQuery = @"
SELECT pg_terminate_backend(pg_stat_activity.pid)
FROM pg_stat_activity
WHERE pg_stat_activity.datname = '$DB_NAME'
  AND pid <> pg_backend_pid();
"@

$terminateResult = psql -h $DB_HOST -p $DB_PORT -U $DB_USERNAME -d postgres -c $terminateQuery 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Host "  ✓ Connections terminated" -ForegroundColor Green
} else {
    Write-Host "  ⚠ Warning: Could not terminate connections (database may not exist yet)" -ForegroundColor Yellow
}

# Step 2: Drop database if exists
Write-Host "[2/4] Dropping database '$DB_NAME'..." -ForegroundColor Cyan
$dropResult = psql -h $DB_HOST -p $DB_PORT -U $DB_USERNAME -d postgres -c "DROP DATABASE IF EXISTS $DB_NAME;" 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Host "  ✓ Database dropped" -ForegroundColor Green
} else {
    Write-Host "  ✗ Error: Failed to drop database" -ForegroundColor Red
    Write-Host "  Error details: $dropResult" -ForegroundColor Gray
    $env:PGPASSWORD = $null
    exit 1
}

# Step 3: Create new database
Write-Host "[3/4] Creating database '$DB_NAME'..." -ForegroundColor Cyan
$createResult = psql -h $DB_HOST -p $DB_PORT -U $DB_USERNAME -d postgres -c "CREATE DATABASE $DB_NAME;" 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Host "  ✓ Database created" -ForegroundColor Green
} else {
    Write-Host "  ✗ Error: Failed to create database" -ForegroundColor Red
    Write-Host "  Error details: $createResult" -ForegroundColor Gray
    $env:PGPASSWORD = $null
    exit 1
}

# Step 4: Grant privileges
Write-Host "[4/4] Setting up permissions..." -ForegroundColor Cyan
$grantResult = psql -h $DB_HOST -p $DB_PORT -U $DB_USERNAME -d postgres -c "GRANT ALL PRIVILEGES ON DATABASE $DB_NAME TO $DB_USERNAME;" 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Host "  ✓ Permissions configured" -ForegroundColor Green
} else {
    Write-Host "  ⚠ Warning: Could not set permissions" -ForegroundColor Yellow
    Write-Host "  Error details: $grantResult" -ForegroundColor Gray
}

# Clear password
$env:PGPASSWORD = $null

Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "Database reset completed successfully!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Yellow
Write-Host "1. Start the payment service: mvn spring-boot:run" -ForegroundColor Gray
Write-Host "2. Hibernate will automatically create tables (ddl-auto: update)" -ForegroundColor Gray
Write-Host "3. Register new users via /api/v1/users/register endpoint" -ForegroundColor Gray
Write-Host ""

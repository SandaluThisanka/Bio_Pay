# Database Reset Scripts

This directory contains scripts to reset the BioPay Payment Service database.

## Scripts Available

### Windows (PowerShell)
- **File**: `reset-database.ps1`
- **Usage**: `.\reset-database.ps1`

### Linux/Mac (Bash)
- **File**: `reset-database.sh`
- **Usage**: `./reset-database.sh`

## What the Scripts Do

1. **Terminate Connections**: Closes all active connections to the database
2. **Drop Database**: Removes the existing database and all its data
3. **Create Database**: Creates a fresh empty database
4. **Set Permissions**: Grants necessary privileges to the database user

## Prerequisites

- PostgreSQL installed and running
- `psql` command-line tool available in PATH
- Database credentials configured (or using defaults)

## Configuration

The scripts use the following environment variables (with defaults):

| Variable | Default | Description |
|----------|---------|-------------|
| `DB_HOST` | `localhost` | Database host |
| `DB_PORT` | `5432` | Database port |
| `DB_NAME` | `biopay_payment` | Database name |
| `DB_USERNAME` | `postgres` | Database username |
| `DB_PASSWORD` | `postgres` | Database password |

## Usage Examples

### Using Defaults
```powershell
# Windows
.\reset-database.ps1

# Linux/Mac
./reset-database.sh
```

### With Custom Configuration
```powershell
# Windows
$env:DB_HOST="localhost"
$env:DB_PORT="5432"
$env:DB_NAME="biopay_payment"
$env:DB_USERNAME="postgres"
$env:DB_PASSWORD="your_password"
.\reset-database.ps1

# Linux/Mac
export DB_HOST="localhost"
export DB_PORT="5432"
export DB_NAME="biopay_payment"
export DB_USERNAME="postgres"
export DB_PASSWORD="your_password"
./reset-database.sh
```

## After Reset

After running the reset script:

1. **Start the Application**
   ```bash
   mvn spring-boot:run
   ```

2. **Tables Auto-Created**
   - Hibernate will automatically create tables (configured with `ddl-auto: update`)
   - Check logs to confirm table creation

3. **Register Test Users**
   ```bash
   curl -X POST http://localhost:8080/api/v1/users/register \
     -H "Content-Type: application/json" \
     -d '{
       "email": "test@example.com",
       "password": "Password123!",
       "fullName": "Test User",
       "nicNumber": "123456789V",
       "phoneNumber": "+94771234567"
     }'
   ```

## Troubleshooting

### "psql: command not found"
- Ensure PostgreSQL client tools are installed
- Add PostgreSQL bin directory to PATH
  - Windows: `C:\Program Files\PostgreSQL\{version}\bin`
  - Linux: Usually `/usr/bin` or `/usr/local/pgsql/bin`
  - Mac: `/Library/PostgreSQL/{version}/bin` or use Homebrew

### "FATAL: password authentication failed"
- Check your database credentials
- Verify PostgreSQL is running: `psql -V`
- Test connection manually: `psql -h localhost -U postgres`

### "database is being accessed by other users"
- Stop the Spring Boot application first
- Close any database GUI tools (pgAdmin, DBeaver, etc.)
- The script will attempt to terminate connections automatically

### Permission Denied (Linux/Mac)
```bash
chmod +x reset-database.sh
```

## Safety Features

- **Confirmation Prompt**: Requires typing "yes" to proceed
- **No Backup**: Script does not create backups (do this manually if needed)
- **Environment Isolation**: Uses environment variables for configuration

## Create Backup Before Reset

```bash
# PostgreSQL backup
pg_dump -h localhost -U postgres -d biopay_payment > backup_$(date +%Y%m%d_%H%M%S).sql

# Restore from backup
psql -h localhost -U postgres -d biopay_payment < backup_20241119_123456.sql
```

## Integration with Development Workflow

### Quick Development Reset
```powershell
# Windows - One-liner
.\reset-database.ps1; mvn spring-boot:run

# Linux/Mac - One-liner
./reset-database.sh && mvn spring-boot:run
```

### With Test Data
Create a `seed-data.sql` file and run after reset:
```bash
psql -h localhost -U postgres -d biopay_payment -f seed-data.sql
```

## Notes

- ⚠️ **Destructive Operation**: All data will be permanently lost
- 🔒 **Development Only**: Not recommended for production use
- 📝 **Schema Migration**: Consider using Flyway or Liquibase for production
- 🔄 **Auto-restart**: Application will recreate schema on next startup

## Support

For issues or questions:
- Check PostgreSQL logs: `/var/log/postgresql/` (Linux) or Event Viewer (Windows)
- Verify application.yml configuration matches database setup
- Ensure PostgreSQL service is running: `systemctl status postgresql` (Linux)

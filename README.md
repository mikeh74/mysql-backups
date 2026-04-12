# MySQL Backups Setup

Automated backup solution for MySQL databases with daily scheduling and automatic retention management.

## Prerequisites

- MySQL/MariaDB server
- Bash shell environment
- Sufficient disk space in `/backups/mysql`

## Setup Instructions

### 1. Create Dedicated Backup User

It's recommended to create a dedicated MySQL user with minimal required permissions for backups.

```sql
CREATE USER 'backup'@'localhost' IDENTIFIED BY 'strong-password';
GRANT SELECT, SHOW VIEW, LOCK TABLES, EVENT, TRIGGER
  ON *.* TO 'backup'@'localhost';
FLUSH PRIVILEGES;
```

### 2. Configure MySQL Credentials

Create a MySQL configuration file to store credentials securely:

```bash
# Create the file
cat > ~/.my.cnf << 'EOF'
[client]
user=backup
password=strong-password
host=localhost
EOF

# Set restrictive permissions (important for security)
chmod 600 ~/.my.cnf
```

### 3. Install Backup Script

Move the backup script to a system location and set appropriate permissions:

```bash
sudo mv ./mysql-backup.sh /usr/local/sbin/mysql-backup.sh
sudo chmod 750 /usr/local/sbin/mysql-backup.sh
```

### 4. Schedule Daily Backups

Configure a cron job to run backups automatically:

```bash
# Edit your crontab
crontab -e
```

Add the following line to schedule backups at 2:30 AM daily:

```
30 2 * * * MYSQL_BACKUP_DATABASES=appdb,wordpress,analytics /usr/local/sbin/mysql-backup.sh >> /var/log/mysql-backup.log 2>&1
```

If you want to use a different client config file at runtime:

```
30 2 * * * MYSQL_BACKUP_DATABASES=appdb,wordpress,analytics MYSQL_BACKUP_CNF_FILE=/etc/mysql/backup-client.cnf /usr/local/sbin/mysql-backup.sh >> /var/log/mysql-backup.log 2>&1
```

## Configuration

The script is configured via environment variables:

| Variable | Required | Description |
|---|---|---|
| `MYSQL_BACKUP_DATABASES` | Yes | Comma-separated list of databases to back up |
| `MYSQL_BACKUP_CNF_FILE` | No | Path to a custom MySQL client config file (`--defaults-extra-file`) |
| `BACKUP_ROOT` | No | Location for backup storage (default: `/backups/mysql`) |
| `RETENTION_DAYS` | No | Number of days to keep backups (default: `14`) |

Example:

```bash
MYSQL_BACKUP_DATABASES=appdb,wordpress,analytics \
MYSQL_BACKUP_CNF_FILE=/etc/mysql/backup-client.cnf \
/usr/local/sbin/mysql-backup.sh
```

To persist these variables, add them to your crontab environment or a systemd service file:

```
30 2 * * * MYSQL_BACKUP_DATABASES=appdb,wordpress,analytics MYSQL_BACKUP_CNF_FILE=/etc/mysql/backup-client.cnf /usr/local/sbin/mysql-backup.sh >> /var/log/mysql-backup.log 2>&1
```

## Backup Structure

```
/backups/mysql/
├── 2026-01-18.tar
├── 2026-01-17.tar
└── 2026-01-16.tar
```

Each tar file contains gzipped SQL dumps for all configured databases.

## Troubleshooting

### Check Backup Logs

```bash
tail -f /var/log/mysql-backup.log
```

### Test Backup Script Manually

```bash
sudo /usr/local/sbin/mysql-backup.sh
```

### Verify Backup Contents

```bash
# List contents of a backup
tar -tvf /backups/mysql/2026-01-18.tar

# Extract a specific database
tar -xf /backups/mysql/2026-01-18.tar
gunzip 2026-01-18/database_name.sql.gz
```

## Security Considerations

- The `~/.my.cnf` file contains sensitive credentials - ensure it has `600` permissions
- The backup user has read-only access to databases
- Backup files should be stored on secure, encrypted storage
- Consider implementing off-site backup copies for disaster recovery

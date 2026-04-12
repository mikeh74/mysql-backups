#!/usr/bin/env bash

# MySQL Backup Script
# Performs daily backups of specified databases with automatic rotation
# Exit on error, undefined variables, and pipeline failures
set -euo pipefail

# ==============================================================================
# CONFIGURATION
# ==============================================================================

# Backup directory structure
BACKUP_ROOT="${BACKUP_ROOT:-/backups/mysql}"
DATE="$(date +%F)"
DAILY_DIR="$BACKUP_ROOT/$DATE"

# Number of days to retain backups
RETENTION_DAYS="${RETENTION_DAYS:-14}"

# Optional custom MySQL client config file
MYSQL_BACKUP_CNF_FILE="${MYSQL_BACKUP_CNF_FILE:-}"
MYSQLDUMP_DEFAULTS_OPTS=()
if [[ -n "$MYSQL_BACKUP_CNF_FILE" ]]; then
  if [[ ! -f "$MYSQL_BACKUP_CNF_FILE" ]]; then
    echo "Error: MYSQL_BACKUP_CNF_FILE does not exist: $MYSQL_BACKUP_CNF_FILE" >&2
    exit 1
  fi
  MYSQLDUMP_DEFAULTS_OPTS=("--defaults-extra-file=$MYSQL_BACKUP_CNF_FILE")
fi

# List of databases to back up (comma-separated via MYSQL_BACKUP_DATABASES env var)
: "${MYSQL_BACKUP_DATABASES:?Error: MYSQL_BACKUP_DATABASES is not set}"
IFS=',' read -r -a DATABASES <<< "$MYSQL_BACKUP_DATABASES"

# ==============================================================================
# BACKUP PROCESS
# ==============================================================================

# Create backup directory for today
mkdir -p "$DAILY_DIR"

echo "Starting MySQL backup for $DATE"

# Back up each database individually
for DB in "${DATABASES[@]}"; do
  echo "Backing up database: $DB..."
  mysqldump \
    "${MYSQLDUMP_DEFAULTS_OPTS[@]}" \
    --single-transaction \
    --quick \
    --routines \
    --triggers \
    --events \
    "$DB" | gzip > "$DAILY_DIR/$DB.sql.gz"
done

# Create tar archive of all backups (files are already gzipped)
echo "Creating archive..."
tar -cf "$BACKUP_ROOT/$DATE.tar" -C "$BACKUP_ROOT" "$DATE"

# Clean up temporary directory
rm -rf "$DAILY_DIR"

# ==============================================================================
# CLEANUP
# ==============================================================================

# Remove backups older than retention period
echo "Removing backups older than $RETENTION_DAYS days..."
find "$BACKUP_ROOT" -name "*.tar" -mtime +"$RETENTION_DAYS" -delete

echo "Backup completed successfully"

#!/usr/bin/env bash
set -euo pipefail

BACKUP_ROOT="/backups/mysql"
DATE="$(date +%F)"
DAILY_DIR="$BACKUP_ROOT/$DATE"
RETENTION_DAYS=14

DATABASES=(
  appdb
  wordpress
  analytics
)

mkdir -p "$DAILY_DIR"

echo "Starting MySQL backup for $DATE"

for DB in "${DATABASES[@]}"; do
  echo "Backing up $DB..."
  mysqldump \
    --single-transaction \
    --quick \
    --routines \
    --triggers \
    --events \
    "$DB" | gzip > "$DAILY_DIR/$DB.sql.gz"
done

# Tar the folder (no gzip — files are already compressed)
tar -cf "$BACKUP_ROOT/$DATE.tar" -C "$BACKUP_ROOT" "$DATE"

# Remove the unarchived folder
rm -rf "$DAILY_DIR"

# Rotate old backups
find "$BACKUP_ROOT" -name "*.tar" -mtime +"$RETENTION_DAYS" -delete

echo "Backup completed successfully"

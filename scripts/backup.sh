#!/bin/bash

# Cloud-1 Backup Script
# Backs up WordPress database and files

DEPLOYMENT_DIR="${1:-/opt/cloud1}"
BACKUP_DIR="${DEPLOYMENT_DIR}/backups"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
DB_BACKUP_FILE="${BACKUP_DIR}/mysql_backup_${TIMESTAMP}.sql.gz"
FILES_BACKUP_FILE="${BACKUP_DIR}/wordpress_backup_${TIMESTAMP}.tar.gz"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log_info() {
  echo -e "${GREEN}[INFO]${NC} $1"
}

log_error() {
  echo -e "${RED}[ERROR]${NC} $1"
}

# Create backup directory
mkdir -p "$BACKUP_DIR"

log_info "Starting backup..."

# Backup MySQL database
log_info "Backing up MySQL database..."
docker exec cloud1_mysql mysqldump \
  --all-databases \
  -u root \
  -p"${MYSQL_ROOT_PASSWORD}" \
  | gzip > "$DB_BACKUP_FILE"

if [ $? -eq 0 ]; then
  log_info "Database backup completed: $DB_BACKUP_FILE"
else
  log_error "Database backup failed"
  exit 1
fi

# Backup WordPress files
log_info "Backing up WordPress files..."
tar -czf "$FILES_BACKUP_FILE" \
  -C "$DEPLOYMENT_DIR" \
  wordpress_data/ \
  2>/dev/null

if [ $? -eq 0 ]; then
  log_info "Files backup completed: $FILES_BACKUP_FILE"
else
  log_error "Files backup failed"
  exit 1
fi

# Clean old backups (keep last 7 days)
log_info "Cleaning old backups..."
find "$BACKUP_DIR" -type f -mtime +7 -delete

log_info "Backup completed successfully"

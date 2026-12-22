#!/usr/bin/env bash
set -euo pipefail

DB_PATH="${1:-database/database.sqlite}"
BACKUP_DIR="${2:-storage/backups}"
RETENTION_DAYS="${3:-14}"

mkdir -p "$BACKUP_DIR"
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
DEST="${BACKUP_DIR}/zylu-${STAMP}.sqlite"

sqlite3 "$DB_PATH" ".backup '${DEST}'"
find "$BACKUP_DIR" -name 'zylu-*.sqlite' -mtime +"$RETENTION_DAYS" -delete
echo "Backup created: ${DEST}"

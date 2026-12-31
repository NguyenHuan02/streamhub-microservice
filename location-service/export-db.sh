#!/usr/bin/env bash
set -euo pipefail

OUT_FILE="${1:-location_db_backup.sql}"
echo "Exporting standalone Location database (location_db) -> ${OUT_FILE} ..."
pg_dump -U "${DB_USERNAME:-postgres}" -h "${DB_HOST:-localhost}" -p "${DB_PORT:-5432}" \
  --clean --if-exists --no-owner --no-privileges location_db > "${OUT_FILE}"
echo "Done! File size: $(ls -lh "${OUT_FILE}" | awk '{print $5}')"
echo "To restore on another server: createdb location_db && psql -U postgres -d location_db -f ${OUT_FILE}"

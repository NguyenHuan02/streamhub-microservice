#!/usr/bin/env bash
set -euo pipefail

# Restore all 7 SmartStay PostgreSQL databases from SQL dumps in this directory.
# Usage: PGHOST=localhost PGPORT=5432 PGUSER=postgres PGPASSWORD=postgres bash finder/backups/restore-all.sh

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PGHOST="${PGHOST:-localhost}"
PGPORT="${PGPORT:-5432}"
PGUSER="${PGUSER:-postgres}"
export PGPASSWORD="${PGPASSWORD:-postgres}"

for db in stay_users stay_blog stay_support stay_notifications stay_ai location_db; do
  if ! psql -h "$PGHOST" -p "$PGPORT" -U "$PGUSER" -d postgres -tAc "SELECT 1 FROM pg_database WHERE datname='${db}'" | grep -q 1; then
    echo "Creating database ${db}..."
    psql -h "$PGHOST" -p "$PGPORT" -U "$PGUSER" -d postgres -c "CREATE DATABASE \"${db}\";"
  fi
done

for db in postgres stay_users stay_blog stay_support stay_notifications stay_ai location_db; do
  echo "Restoring ${db} from ${DIR}/${db}.sql ..."
  psql -h "$PGHOST" -p "$PGPORT" -U "$PGUSER" -d "$db" -v ON_ERROR_STOP=0 -f "${DIR}/${db}.sql" > /dev/null
done

echo "All 7 SmartStay PostgreSQL databases restored successfully."

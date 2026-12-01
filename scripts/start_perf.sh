#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

set -a
source "$ROOT_DIR/.env.perf"
set +a

: "${F_DBOWNER:?Variable is not defined}"
: "${F_DBOWNER_PASS:?Variable is not defined}"
: "${F_DB:?Variable is not defined}"
: "${SUPERUSER:?Variable is not defined}"
: "${PGHOST=localhost}"
: "${PGPORT=5432}"

psql -X -w -h "$PGHOST" -p "$PGPORT" -U "$SUPERUSER" -d postgres \
  -v ON_ERROR_STOP=1 \
  -v dbname="$F_DB" \
  -v owner_role="$F_DBOWNER" \
  -v owner_pass="$F_DBOWNER_PASS" \
  -f "$ROOT_DIR/start/00_start.sql"

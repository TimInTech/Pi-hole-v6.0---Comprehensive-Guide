#!/usr/bin/env bash
set -euo pipefail

# Diagnose only: a DB replacement discards query history and must be planned.
db=/etc/pihole/pihole-FTL.db
command -v sqlite3 >/dev/null || { echo 'sqlite3 not found' >&2; exit 1; }
[[ -f $db ]] || { echo "Database missing: $db" >&2; exit 1; }
result=$(sudo sqlite3 "$db" 'PRAGMA integrity_check;')
if [[ $result == ok ]]; then
  echo 'FTL database integrity check passed.'
else
  printf 'FTL database integrity check failed:\n%s\n' "$result" >&2
  echo 'Export configuration, stop FTL, and preserve the DB and its WAL/SHM files before any recovery attempt.' >&2
  exit 1
fi

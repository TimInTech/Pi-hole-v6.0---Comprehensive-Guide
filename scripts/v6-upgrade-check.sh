#!/usr/bin/env bash
set -euo pipefail

# Read-only checks for a native Pi-hole installation after an upgrade.
failures=0
ok() { printf '[OK] %s\n' "$*"; }
warn() { printf '[WARN] %s\n' "$*" >&2; }
fail() { printf '[FAIL] %s\n' "$*" >&2; failures=$((failures + 1)); }

command -v systemctl >/dev/null || { echo 'systemctl not found; use Docker checks for containers.' >&2; exit 2; }

if systemctl is-active --quiet pihole-FTL; then
  ok 'pihole-FTL is active.'
else
  fail 'pihole-FTL is inactive.'
fi

if [[ -f /etc/pihole/pihole.toml ]]; then
  ok 'pihole.toml exists.'
else
  warn 'pihole.toml is missing; inspect FTL logs and configuration.'
fi

if command -v ss >/dev/null; then
  if ss -lntu | grep -q ':53 '; then
    ok 'A process listens on port 53; inspect its owner with sudo ss -lntup.'
  else
    fail 'No process listens on port 53.'
  fi
else
  warn 'ss is unavailable; listener check skipped.'
fi

if command -v dig >/dev/null; then
  if [[ -n $(dig +time=2 +tries=1 +short @127.0.0.1 pi.hole A 2>/dev/null) ]]; then
    ok 'Local Pi-hole DNS answers.'
  else
    fail 'Local Pi-hole DNS did not answer.'
  fi
else
  warn 'dig is unavailable; DNS check skipped.'
fi

if command -v sqlite3 >/dev/null && [[ -r /etc/pihole/pihole-FTL.db ]]; then
  if [[ $(sqlite3 /etc/pihole/pihole-FTL.db 'PRAGMA integrity_check;' 2>/dev/null) == ok ]]; then
    ok 'FTL database integrity check passed.'
  else
    warn 'FTL database integrity check failed; preserve DB and WAL/SHM files before recovery.'
  fi
else
  warn 'SQLite or readable FTL database is unavailable; integrity check skipped.'
fi

if (( failures > 0 )); then
  exit 1
fi

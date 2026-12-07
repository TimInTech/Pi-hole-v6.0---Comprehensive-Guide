#!/usr/bin/env bash
set -euo pipefail

# Diagnostic helper. A 403 does not by itself prove a permissions problem.
command -v systemctl >/dev/null || { echo 'systemctl not found' >&2; exit 1; }
systemctl --no-pager status pihole-FTL || true
if command -v ss >/dev/null; then
  ss -lntp | grep -E ':(80|443|8080) ' || true
fi
printf '\nCheck the configured webserver.port and the webserver log.\n'
printf 'If installation files are damaged, use sudo pihole repair.\n'

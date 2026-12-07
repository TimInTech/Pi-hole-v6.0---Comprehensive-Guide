#!/usr/bin/env bash
set -euo pipefail

# Diagnose before changing retention or gravity settings.
command -v ps >/dev/null && ps -eo pid,comm,%cpu,%mem --sort=-%cpu | sed -n '1,15p'
command -v journalctl >/dev/null && journalctl -u pihole-FTL -n 40 --no-pager || true
printf '\nFor reduced query history retention, run scripts/optimize-gui.sh explicitly.\n'

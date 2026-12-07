#!/usr/bin/env bash
set -euo pipefail

command -v pihole-FTL >/dev/null || { echo 'pihole-FTL not found' >&2; exit 1; }

# Shorten query history retention on small devices. This does not fix every
# cause of a slow UI; inspect CPU, memory, storage and logs if issues persist.
sudo pihole-FTL --config database.maxDBdays 14
printf 'Set database.maxDBdays to 14. Check query history requirements.\n'

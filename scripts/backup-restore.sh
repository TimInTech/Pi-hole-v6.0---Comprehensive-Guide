#!/usr/bin/env bash
set -euo pipefail

usage() {
  printf 'Usage: %s backup [directory] | restore <teleporter.zip>\n' "$0" >&2
  exit 2
}

[[ $# -ge 1 ]] || usage
command -v pihole-FTL >/dev/null || { echo 'pihole-FTL not found' >&2; exit 1; }

case "$1" in
  backup)
    backup_dir=${2:-./pihole-backups}
    mkdir -p "$backup_dir"
    backup_dir=$(cd "$backup_dir" && pwd)
    (cd "$backup_dir" && sudo pihole-FTL --teleporter)
    printf 'Teleporter archive created in %s\n' "$backup_dir"
    printf 'Back up pihole-FTL.db separately if query history is needed.\n'
    ;;
  restore)
    [[ $# -eq 2 && -f $2 ]] || usage
    archive=$(realpath "$2")
    [[ $archive == *.zip ]] || { echo 'Expected a Teleporter ZIP archive' >&2; exit 2; }
    sudo pihole-FTL --teleporter "$archive"
    ;;
  *) usage ;;
esac

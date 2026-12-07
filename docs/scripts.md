# Script reference

Run scripts from the repository root. Read the script before using it on a live DNS server. Native Pi-hole commands need a local Pi-hole installation; Docker commands need Docker access. The scripts do not install Pi-hole.

| Script | Use | Effect |
| --- | --- | --- |
| `scripts/docker-verify.sh [IP] [WEB_PORT]` | Check a running Docker deployment. | Reads container status and tests HTTP and DNS. Default IP is `127.0.0.1`; web port is detected from 80 or 8080. |
| `scripts/v6-upgrade-check.sh` | Check a native installation after an upgrade. | Reads service status, listeners, Unbound reachability and SQLite integrity. |
| `scripts/fix-ui-403.sh` | Investigate an inaccessible admin UI. | Reads FTL service status and web listeners; changes nothing. |
| `scripts/fix-ftl-db.sh` | Check suspected query database corruption. | Runs SQLite `PRAGMA integrity_check`; changes nothing. |
| `scripts/fix-high-cpu.sh` | Investigate high CPU or memory use. | Prints processes and recent FTL journal entries; changes nothing. |
| `scripts/optimize-gui.sh` | Shorten query history on limited hardware. | Sets `database.maxDBdays=14` with the v6 FTL CLI. |
| `scripts/backup-restore.sh backup [DIR]` | Export a v6 Teleporter archive. | Writes a ZIP archive to `DIR` (default: `./pihole-backups`). |
| `scripts/backup-restore.sh restore FILE.zip` | Import a Teleporter archive. | Changes Pi-hole configuration from the archive. |
| `scripts/enable-dhcp.sh START END ROUTER` | Enable native Pi-hole DHCP after planning the LAN range. | Sets the v6 DHCP range, router and active flag after an interactive prompt. |

A Teleporter export contains configuration, but long-term query history in `pihole-FTL.db` needs a separate backup. The database integrity helper does not repair or discard data. For Docker, use the relevant container or Compose commands rather than native systemd helpers.

`fix-*` names are retained for existing links, although the database, UI and CPU helpers now diagnose before any manual recovery. See [troubleshooting](../TROUBLESHOOTING.md) for what to check next.

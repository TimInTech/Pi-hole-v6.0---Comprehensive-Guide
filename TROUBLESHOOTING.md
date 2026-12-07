# Pi-hole v6 troubleshooting

Start with `pihole status` on Linux or `docker compose ps` and `docker compose logs pihole` in Docker. Check the actual version with `pihole version`; the components and Docker image have separate release versions.

## DNS does not answer

1. Check who owns port 53: `sudo ss -lntup | grep ':53 '`. A listener such as `systemd-resolved` may conflict, but do not disable it until the host's own DNS path is understood.
2. Query Pi-hole directly: `dig @<pihole-ip> example.com`. Check that the router distributes this address to clients, including IPv6 DNS if enabled.
3. In Docker bridge mode, confirm `FTLCONF_dns_listeningMode=ALL`, both TCP and UDP port 53 mappings, and a working upstream. For Unbound, test `dig @127.0.0.1 -p 5335 example.com` on the appropriate host.
4. If gravity lists fail to download, check the container or host's own DNS and connectivity before running `pihole updateGravity`.

## Admin UI unavailable or returns 403

Check the port configured by `webserver.port` and the Compose port mapping. The root Compose file uses host port 80; the bridge example uses host port 8080. Inspect `journalctl -u pihole-FTL -n 100 --no-pager` on Linux or `docker compose logs pihole` in Docker. The helper `scripts/fix-ui-403.sh` reports service and port status. If installation files are damaged, use `sudo pihole repair` on Linux.

## Suspected FTL database corruption

Run `sudo bash scripts/fix-ftl-db.sh` to check SQLite integrity. A failed check is a reason to preserve the database and its `-wal`/`-shm` files before further action, not proof of a particular migration bug. Export a Teleporter archive and plan a separate backup of query history. Do not move or replace a live database as a routine first step.

## DHCP or client visibility

Confirm the Pi-hole host has a stable IP and that only one DHCP server is active. Check router DHCP option 6 or Pi-hole's DHCP settings. Renew a client lease and inspect the DNS server actually received by that client. For Docker DHCP, read the [network mode guidance](https://docs.pi-hole.net/docker/dhcp/) before enabling it. The optional `scripts/enable-dhcp.sh` changes v6 settings after an interactive prompt.

## Collect diagnostics

Use `pihole debug` on Linux or `docker exec pihole pihole debug` in Docker. Review the report before sharing a token or logs, as network details may be included. See the [official command reference](https://docs.pi-hole.net/main/pihole-command/).

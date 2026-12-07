# Migrate Docker Pi-hole from v5 to v6

Pi-hole v6 replaces many Docker environment variables and uses FTL's built-in web server. Plan this as a service change: DNS may be unavailable while the container is stopped. Keep a rollback copy until clients resolve through the new container.

## Before the change

1. Record the current image tag, Compose file and router DNS setting.
2. Export a Teleporter archive from the v5 web UI. Keep a separate backup of the persistent `/etc/pihole` directory; Teleporter does not cover long-term query history.
3. Note custom files mounted at `/etc/dnsmasq.d`. In v6 they are not read by default.
4. Check whether host ports 53 and 80 are free for the new deployment. If port 80 is used, choose the [bridge example](examples/docker-compose.bridge.yml), which maps the UI to 8080.

## Update the configuration

Replace old variables according to the [official v5 to v6 mapping](https://docs.pi-hole.net/docker/upgrading/v5-v6/):

| v5 | v6 |
| --- | --- |
| `WEBPASSWORD` | `FTLCONF_webserver_api_password` |
| `PIHOLE_DNS_` | `FTLCONF_dns_upstreams` |
| `DNSMASQ_LISTENING` | `FTLCONF_dns_listeningMode` |
| `DHCP_ACTIVE` | `FTLCONF_dhcp_active` |
| `DHCP_START`, `DHCP_END`, `DHCP_ROUTER` | `FTLCONF_dhcp_start`, `FTLCONF_dhcp_end`, `FTLCONF_dhcp_router` |

For Docker bridge networking, set `FTLCONF_dns_listeningMode=ALL`. Persist `/etc/pihole`. If you need custom dnsmasq files, retain their mount and enable `FTLCONF_misc_etc_dnsmasq_d=true` after checking the directives for conflicts. Do not copy obsolete v5 variables unchanged. A private `.env` file should hold the admin password; keep it out of Git.

## Switch and verify

From the directory containing your updated Compose file:

```bash
docker compose config --quiet
docker compose down
docker compose up -d
docker compose ps
docker compose logs --tail=100 pihole
```

Run `docker compose down` with the same `-f` selection used for the old stack. Do not add `-v`: it would remove named volumes. If the old deployment used a different volume or bind path, migrate that data deliberately rather than starting with an empty directory.

Check the admin UI at the published host port and query `dig @<host-ip> example.com`. Also check a client query in the Pi-hole dashboard. If either check fails, inspect the logs and port mappings before changing router DNS. Keep the old image tag and data backup until the new setup is stable.

See [Docker v6](docs/docker-v6.md) for the example layouts and [troubleshooting](TROUBLESHOOTING.md) for symptom-based checks.

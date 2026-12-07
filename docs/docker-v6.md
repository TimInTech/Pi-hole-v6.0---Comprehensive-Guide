# Docker Compose with Pi-hole v6

Use the root [Compose file](../docker-compose.yml) for a simple DNS-only installation. The [bridge example](../examples/docker-compose.bridge.yml) maps the UI to host port 8080. The [host and Unbound example](../examples/docker-compose.host-unbound.yml) binds Pi-hole directly to host ports 53 and 80 and publishes Unbound only on host loopback port 5335.

## Start an example

From the repository root:

```bash
cp .env.example .env
# Set a strong PIHOLE_PASSWORD in .env.
docker compose -f examples/docker-compose.bridge.yml config
docker compose -f examples/docker-compose.bridge.yml up -d
```

Run only one example at a time: they use the same persistent `etc-pihole` directory. Check for host port conflicts first. For repeatable updates, set `PIHOLE_IMAGE` to a tested tag in `.env`; `latest` follows new releases.

## v5 to v6 settings

| v5 | v6 |
| --- | --- |
| `WEBPASSWORD` | `FTLCONF_webserver_api_password` |
| `PIHOLE_DNS_` | `FTLCONF_dns_upstreams` |
| `DNSMASQ_LISTENING` | `FTLCONF_dns_listeningMode` |
| `DHCP_ACTIVE` | `FTLCONF_dhcp_active` |
| `DHCP_START`, `DHCP_END`, `DHCP_ROUTER` | `FTLCONF_dhcp_start`, `FTLCONF_dhcp_end`, `FTLCONF_dhcp_router` |

Use `FTLCONF_dns_listeningMode=ALL` in bridge mode. The volume `/etc/pihole` persists Pi-hole's main configuration and databases. If existing custom dnsmasq files are needed, mount `/etc/dnsmasq.d` and explicitly enable `FTLCONF_misc_etc_dnsmasq_d=true` after checking their contents.

## DHCP and Unbound

Docker host networking is the straightforward choice for DHCP broadcasts. The host and Unbound example leaves DHCP off until you provide the correct range and router IP. Keep only one DHCP server active on a LAN, and arrange the change while you still have a way to restore network access.

In the host example, Pi-hole connects to Unbound through `127.0.0.1#5335` because the Unbound container publishes its DNS port on the host loopback interface. Verify both services and test `dig @127.0.0.1 -p 5335 example.com` on the host.

The `mvance/unbound` image forwards to Cloudflare over TLS by default; this example is **not** a recursive resolver setup. To use Unbound recursively, supply and test a separate Unbound configuration. See the [image documentation](https://github.com/MatthewVance/unbound-docker#standard-usage).

See the [official Docker guide](https://docs.pi-hole.net/docker/), [Docker DHCP guidance](https://docs.pi-hole.net/docker/dhcp/), and [v5 to v6 migration reference](https://docs.pi-hole.net/docker/upgrading/v5-v6/).

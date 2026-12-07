# Pi-hole v6 Guide

Set up Pi-hole on Linux or Docker, migrate an existing installation, and find DNS problems without guessing at fixes.

This repository is a **community guide with Compose examples and small diagnostic scripts**. It does not install or maintain Pi-hole for you. The [Pi-hole documentation](https://docs.pi-hole.net/) remains the reference for supported settings and releases.

[![CI](https://github.com/TimInTech/Pi-hole-v6.0---Comprehensive-Guide/actions/workflows/ci-sanity.yml/badge.svg)](https://github.com/TimInTech/Pi-hole-v6.0---Comprehensive-Guide/actions/workflows/ci-sanity.yml)
[![Pi-hole v6](https://img.shields.io/badge/Pi--hole-v6-E34B4B?logo=pihole&logoColor=white)](https://pi-hole.net/)
[![MIT license](https://img.shields.io/badge/license-MIT-blue)](LICENSE)

English · [Deutsch](README.de.md)

[Quick start](#quick-start) · [Deployment options](#deployment-options) · [Configuration](#configuration) · [Troubleshooting](#troubleshooting) · [Documentation](#documentation)

## At a glance

```text
Devices ── DNS queries ──▶ Pi-hole :53 ──▶ Upstream DNS
                              │
                              └──── Admin UI :80 (or :8080 in the bridge example)
```

- **Start with one working setup.** The root Compose file runs Pi-hole with DNS and the web UI; the examples add a different web port or an Unbound upstream.
- **Move from v5 deliberately.** The migration guide maps old Docker variables to v6 settings and keeps persistent data in view.
- **Diagnose before changing state.** The scripts check services, ports and database integrity. DHCP and retention changes are separate, explicit actions.
- **Keep the network in view.** Router, client and IPv6 DNS settings determine whether queries actually reach Pi-hole.

## Requirements

| Path | You need |
| --- | --- |
| Linux host | A supported Linux distribution, a stable host IP, `sudo`, and free DNS port 53. Follow the [official prerequisites](https://docs.pi-hole.net/main/prerequisites/). |
| Docker | Docker Engine with Compose, a stable host IP, free host TCP/UDP port 53 and TCP port 80 (or 8080 for the bridge example). |
| Verification | `dig` from another machine or the host; on Debian/Ubuntu, it is provided by `dnsutils`. |

Run the examples on a trusted LAN. Check host port conflicts before changing router DNS. The host-network example is intended for a Linux Docker host and has additional port constraints.

## Quick start

### Docker Compose

From a Linux host with Docker Compose installed:

```bash
git clone https://github.com/TimInTech/Pi-hole-v6.0---Comprehensive-Guide.git
cd Pi-hole-v6.0---Comprehensive-Guide
cp .env.example .env
```

Edit `.env`: set `PIHOLE_PASSWORD` to a strong password. Then validate and start:

```bash
docker compose config --quiet
docker compose up -d
docker compose ps
docker compose logs --tail=50 pihole
```

Open `http://<host-ip>/admin/` and test DNS on the Docker host:

```bash
dig @127.0.0.1 example.com
```

Replace `<host-ip>` in the URL with the Docker host's LAN address. Also query that LAN address from another client. Successful answers and matching queries in the Pi-hole dashboard show that both paths work. Only then configure your router to distribute the LAN IP as DNS; see [router DNS setup](docs/router-dns.md). Keep `.env` private. The Compose file uses the latest Pi-hole image by default; set `PIHOLE_IMAGE` in `.env` to a tested tag when you need repeatable updates.

### Linux host without Docker

Use the [official basic installation guide](https://docs.pi-hole.net/main/basic-install/). Once installed:

```bash
sudo systemctl status pihole-FTL
sudo pihole setpassword
```

Open `http://<host-ip>/admin/`, query the host with `dig @127.0.0.1 example.com`, then test its LAN IP from another client before changing the router's LAN DNS. This repository's Compose file and Docker scripts are not needed for a native installation.

## Deployment options

| Scenario | File | Web UI on host | DHCP |
| --- | --- | --- | --- |
| Simple Docker setup | [docker-compose.yml](docker-compose.yml) | 80 | Off |
| Docker bridge with port 80 already in use | [bridge example](examples/docker-compose.bridge.yml) | 8080 | Off |
| Docker host network with Unbound upstream | [host and Unbound example](examples/docker-compose.host-unbound.yml) | 80 | Off by default |

Start an example from the repository root with `docker compose -f examples/<filename>.yml up -d`. Stop the current stack first: all examples use the same persistent `etc-pihole` directory. The Unbound image in the host example **forwards to Cloudflare over TLS by default**; it is not configured for recursive resolution. See [Docker and Unbound details](docs/docker-v6.md).

## Configuration

| Setting | Purpose |
| --- | --- |
| `PIHOLE_PASSWORD` in `.env` | Sets `FTLCONF_webserver_api_password`; required by these Compose files. |
| `TZ` in `.env` | Time zone; defaults to `Europe/Berlin`. |
| `PIHOLE_IMAGE` in `.env` | Optional tested image tag; otherwise `pihole/pihole:latest`. |
| `FTLCONF_dns_upstreams` | DNS resolver used after Pi-hole filtering. |
| `FTLCONF_dns_listeningMode=ALL` | Required for the Docker bridge examples to accept forwarded DNS queries. |

Pi-hole v6 uses `FTLCONF_*` environment variables in Docker. If migrating custom files from `/etc/dnsmasq.d`, keep the mount and enable `FTLCONF_misc_etc_dnsmasq_d=true` after reviewing them. The main state lives in `/etc/pihole`. The [migration guide](MIGRATION.md) covers these differences step by step.

## Troubleshooting

Start with the least disruptive checks:

```bash
docker compose ps
docker compose logs --tail=100 pihole
dig @127.0.0.1 example.com
```

For a native installation, use `pihole status` and `journalctl -u pihole-FTL -n 100 --no-pager`. The [troubleshooting guide](TROUBLESHOOTING.md) covers port conflicts, web UI access, upstream DNS, database checks and DHCP. The [script reference](docs/scripts.md) explains what each helper reads or changes. Do not treat a 403 response or an empty DNS result as proof of database corruption.

## Documentation

| Guide | What it covers |
| --- | --- |
| [Docker v6](docs/docker-v6.md) | Compose modes, Unbound, optional DHCP and v6 settings. |
| [Migrate from v5](MIGRATION.md) | Backup, variable mapping and verification. |
| [Router DNS](docs/router-dns.md) | Distributing Pi-hole to IPv4 and IPv6 clients. |
| [IPv6 and encrypted DNS](docs/ipv6-doh.md) | Recognizing DNS paths outside Pi-hole. |
| [Small devices](docs/pi-zero-v6.md) | Limited hardware and query history. |
| [Scripts](docs/scripts.md) | Inputs, effects and when to use each helper. |
| [Troubleshooting](TROUBLESHOOTING.md) | Symptom-based checks. |

## Scope and contributing

This guide supplies examples, not an unattended deployment or a guarantee that every router and Docker host behaves alike. Validate ports, address ranges and upstream resolvers in your own network. For an automated native Pi-hole and Unbound setup, see the separate [Pi-hole + Unbound project](https://github.com/TimInTech/Pi-hole-Unbound-PiAlert-Setup).

Corrections and tested examples are welcome. Read [CONTRIBUTING.md](CONTRIBUTING.md) before opening a pull request; use [GitHub Issues](https://github.com/TimInTech/Pi-hole-v6.0---Comprehensive-Guide/issues) for guide errors. This project is maintained by TimInTech and licensed under [MIT](LICENSE).

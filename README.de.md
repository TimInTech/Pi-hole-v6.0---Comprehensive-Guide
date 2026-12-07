# Pi-hole v6 Leitfaden

Pi-hole auf Linux oder Docker einrichten, eine bestehende Installation migrieren und DNS-Probleme ohne blindes Ausprobieren eingrenzen.

Dieses Repository ist ein **Community-Leitfaden mit Compose-Beispielen und kleinen Diagnoseskripten**. Es installiert und verwaltet Pi-hole nicht automatisch. Die [Pi-hole-Dokumentation](https://docs.pi-hole.net/) bleibt die Referenz für unterstützte Einstellungen und Versionen.

[![CI](https://github.com/TimInTech/Pi-hole-v6.0---Comprehensive-Guide/actions/workflows/ci-sanity.yml/badge.svg)](https://github.com/TimInTech/Pi-hole-v6.0---Comprehensive-Guide/actions/workflows/ci-sanity.yml)
[![Pi-hole v6](https://img.shields.io/badge/Pi--hole-v6-E34B4B?logo=pihole&logoColor=white)](https://pi-hole.net/)
[![MIT-Lizenz](https://img.shields.io/badge/license-MIT-blue)](LICENSE)

[English](README.md) · Deutsch

[Schnellstart](#schnellstart) · [Betriebsarten](#betriebsarten) · [Konfiguration](#konfiguration) · [Fehlersuche](#fehlersuche) · [Dokumentation](#dokumentation)

## Überblick

```text
Geräte ── DNS-Anfragen ──▶ Pi-hole :53 ──▶ Upstream-DNS
                                │
                                └──── Admin-UI :80 (im Bridge-Beispiel :8080)
```

- **Mit einer funktionierenden Basis beginnen.** Die Compose-Hauptdatei startet Pi-hole mit DNS und Weboberfläche; Beispiele zeigen einen anderen Webport oder Unbound als Upstream.
- **v5 bewusst migrieren.** Der Migrationsleitfaden ordnet alte Docker-Variablen den v6-Einstellungen zu und berücksichtigt persistente Daten.
- **Vor Änderungen diagnostizieren.** Skripte prüfen Dienste, Ports und Datenbankintegrität. DHCP und Aufbewahrungsdauer werden nur durch gesonderte Aktionen geändert.
- **Das Netz mitprüfen.** Router, Clients und IPv6-DNS entscheiden, ob Anfragen Pi-hole überhaupt erreichen.

## Voraussetzungen

| Weg | Benötigt |
| --- | --- |
| Linux-Host | Unterstützte Linux-Distribution, feste Host-IP, `sudo` und freien DNS-Port 53. Siehe die [offiziellen Voraussetzungen](https://docs.pi-hole.net/main/prerequisites/). |
| Docker | Docker Engine mit Compose, feste Host-IP, freie Host-Ports 53/TCP und UDP sowie 80/TCP (oder 8080 im Bridge-Beispiel). |
| Prüfung | `dig` auf einem Client oder Host; unter Debian/Ubuntu im Paket `dnsutils`. |

Die Beispiele sind für ein vertrauenswürdiges LAN gedacht. Prüfe Portkonflikte, bevor du den Router umstellst. Das Hostnetz-Beispiel ist für einen Linux-Docker-Host vorgesehen und benötigt freie Host-Ports.

## Schnellstart

### Docker Compose

Auf einem Linux-Host mit Docker Compose:

```bash
git clone https://github.com/TimInTech/Pi-hole-v6.0---Comprehensive-Guide.git
cd Pi-hole-v6.0---Comprehensive-Guide
cp .env.example .env
```

Setze `PIHOLE_PASSWORD` in `.env` auf ein sicheres Passwort. Dann Konfiguration prüfen und starten:

```bash
docker compose config --quiet
docker compose up -d
docker compose ps
docker compose logs --tail=50 pihole
```

Öffne `http://<host-ip>/admin/` und teste DNS auf dem Docker-Host:

```bash
dig @127.0.0.1 example.com
```

Ersetze `<host-ip>` in der URL durch die LAN-Adresse des Docker-Hosts. Frage diese LAN-Adresse zusätzlich von einem anderen Client ab. Antworten und passende Anfragen im Pi-hole-Dashboard zeigen, dass beide Wege funktionieren. Erst danach die Router-DNS-Einstellung auf die LAN-IP setzen; siehe [Router-DNS](docs/router-dns.md). Halte `.env` geheim. Standardmäßig nutzt Compose das neueste Pi-hole-Image. Für reproduzierbare Updates kannst du `PIHOLE_IMAGE` in `.env` auf einen getesteten Tag setzen.

### Linux-Host ohne Docker

Nutze die [offizielle Installationsanleitung](https://docs.pi-hole.net/main/basic-install/). Danach:

```bash
sudo systemctl status pihole-FTL
sudo pihole setpassword
```

Öffne `http://<host-ip>/admin/`, teste mit `dig @127.0.0.1 example.com` und frage die LAN-IP auch von einem anderen Client ab, bevor du sie als LAN-DNS im Router einträgst. Die Compose-Datei und Docker-Skripte dieses Repositories brauchst du für eine native Installation nicht.

## Betriebsarten

| Szenario | Datei | Weboberfläche am Host | DHCP |
| --- | --- | --- | --- |
| Einfache Docker-Installation | [docker-compose.yml](docker-compose.yml) | 80 | Aus |
| Docker-Bridge, wenn Port 80 belegt ist | [Bridge-Beispiel](examples/docker-compose.bridge.yml) | 8080 | Aus |
| Docker-Hostnetz mit Unbound-Upstream | [Hostnetz- und Unbound-Beispiel](examples/docker-compose.host-unbound.yml) | 80 | Standardmäßig aus |

Starte ein Beispiel aus dem Repository-Hauptverzeichnis mit `docker compose -f examples/<dateiname>.yml up -d`. Beende vorher den aktuellen Stack: Alle Beispiele verwenden dasselbe persistente Verzeichnis `etc-pihole`. Das Unbound-Image im Hostnetz-Beispiel **leitet standardmäßig per TLS an Cloudflare weiter**; es ist nicht für rekursive Auflösung eingerichtet. Näheres unter [Docker und Unbound](docs/docker-v6.md).

## Konfiguration

| Einstellung | Zweck |
| --- | --- |
| `PIHOLE_PASSWORD` in `.env` | Setzt `FTLCONF_webserver_api_password`; für diese Compose-Dateien Pflicht. |
| `TZ` in `.env` | Zeitzone; Standard ist `Europe/Berlin`. |
| `PIHOLE_IMAGE` in `.env` | Optionaler getesteter Image-Tag; sonst `pihole/pihole:latest`. |
| `FTLCONF_dns_upstreams` | Resolver nach dem Pi-hole-Filter. |
| `FTLCONF_dns_listeningMode=ALL` | Damit die Bridge-Beispiele weitergeleitete DNS-Anfragen annehmen. |

Pi-hole v6 verwendet in Docker Umgebungsvariablen mit `FTLCONF_*`. Bei eigenen Dateien in `/etc/dnsmasq.d` das Volume beibehalten und nach Prüfung `FTLCONF_misc_etc_dnsmasq_d=true` setzen. Der Hauptzustand liegt in `/etc/pihole`. Der [Migrationsleitfaden](MIGRATION.md) beschreibt den Umstieg Schritt für Schritt.

## Fehlersuche

Beginne mit Prüfungen, die nichts verändern:

```bash
docker compose ps
docker compose logs --tail=100 pihole
dig @127.0.0.1 example.com
```

Bei nativer Installation helfen `pihole status` und `journalctl -u pihole-FTL -n 100 --no-pager`. Die [Fehlersuche](TROUBLESHOOTING.md) behandelt Portkonflikte, Weboberfläche, Upstream-DNS, Datenbank und DHCP. Die [Skriptreferenz](docs/scripts.md) nennt Wirkung und Voraussetzungen jedes Helfers. Ein HTTP-403-Fehler oder eine leere DNS-Antwort belegt noch keine beschädigte Datenbank.

## Dokumentation

| Leitfaden | Inhalt |
| --- | --- |
| [Docker v6](docs/docker-v6.md) | Compose-Modi, Unbound, optionales DHCP und v6-Einstellungen. |
| [Migration von v5](MIGRATION.md) | Backup, Variablen und Prüfung. |
| [Router-DNS](docs/router-dns.md) | Pi-hole an IPv4- und IPv6-Clients verteilen. |
| [IPv6 und verschlüsseltes DNS](docs/ipv6-doh.md) | DNS-Wege an Pi-hole vorbei erkennen. |
| [Kleine Geräte](docs/pi-zero-v6.md) | Begrenzte Hardware und Abfrageverlauf. |
| [Skripte](docs/scripts.md) | Eingaben, Auswirkungen und Einsatz der Helfer. |
| [Fehlersuche](TROUBLESHOOTING.md) | Prüfungen nach Symptomen. |

## Umfang und Mitarbeit

Dieser Leitfaden liefert Beispiele, keine unbeaufsichtigte Installation und keine Garantie für jedes Router- oder Docker-Setup. Prüfe Ports, Adressbereiche und Upstream-Resolver in deinem Netz. Für eine automatisierte native Pi-hole- und Unbound-Einrichtung gibt es das separate [Pi-hole + Unbound-Projekt](https://github.com/TimInTech/Pi-hole-Unbound-PiAlert-Setup).

Korrekturen und getestete Beispiele sind willkommen. Lies vor einem Pull Request die [Beitragsregeln](CONTRIBUTING.md); Fehler im Leitfaden kannst du unter [GitHub Issues](https://github.com/TimInTech/Pi-hole-v6.0---Comprehensive-Guide/issues) melden. Maintainer ist TimInTech; das Projekt steht unter der [MIT-Lizenz](LICENSE).

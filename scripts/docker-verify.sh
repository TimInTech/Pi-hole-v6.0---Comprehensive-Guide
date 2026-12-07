#!/usr/bin/env bash
set -euo pipefail

# Read-only checks for the Compose examples. Run on the Docker host.
# Usage: scripts/docker-verify.sh [PIHOLE_IP] [WEB_PORT]

pihole_ip=${1:-127.0.0.1}
web_port=${2:-}
failures=0

ok() { printf '[OK] %s\n' "$*"; }
warn() { printf '[WARN] %s\n' "$*" >&2; }
fail() { printf '[FAIL] %s\n' "$*" >&2; failures=$((failures + 1)); }

if ! command -v docker >/dev/null || ! docker info >/dev/null 2>&1; then
  fail 'Docker is unavailable or the daemon cannot be reached.'
  exit 1
fi

if [[ $(docker inspect --format '{{.State.Running}}' pihole 2>/dev/null || true) == true ]]; then
  ok 'Pi-hole container is running.'
else
  fail 'Pi-hole container is not running.'
fi

if command -v curl >/dev/null; then
  if [[ -z $web_port ]]; then
    for candidate in 80 8080; do
      if curl -fsS --max-time 3 "http://${pihole_ip}:${candidate}/admin/" >/dev/null 2>&1; then
        web_port=$candidate
        break
      fi
    done
  fi
  if [[ -n $web_port ]] && curl -fsS --max-time 3 "http://${pihole_ip}:${web_port}/admin/" >/dev/null 2>&1; then
    ok "Admin UI responds on ${pihole_ip}:${web_port}."
  else
    fail 'Admin UI did not respond on the selected or default web ports.'
  fi
else
  warn 'curl is unavailable; HTTP check skipped.'
fi

if command -v dig >/dev/null; then
  if [[ -n $(dig +time=2 +tries=1 +short @"${pihole_ip}" pi.hole A 2>/dev/null) ]]; then
    ok "Pi-hole answers local DNS on ${pihole_ip}:53."
  else
    fail "Pi-hole did not answer local DNS on ${pihole_ip}:53."
  fi
  if [[ -n $(dig +time=2 +tries=1 +short @"${pihole_ip}" example.com A 2>/dev/null) ]]; then
    ok 'Upstream DNS resolves example.com.'
  else
    fail 'Upstream DNS did not resolve example.com.'
  fi
else
  warn 'dig is unavailable; DNS checks skipped.'
fi

if [[ $(docker inspect --format '{{.State.Running}}' unbound 2>/dev/null || true) == true ]]; then
  if command -v dig >/dev/null && [[ -n $(dig +time=2 +tries=1 +short @127.0.0.1 -p 5335 example.com A 2>/dev/null) ]]; then
    ok 'Unbound responds on host loopback port 5335.'
  else
    warn 'Unbound is running, but no DNS answer was observed on 127.0.0.1:5335.'
  fi
fi

if (( failures > 0 )); then
  exit 1
fi

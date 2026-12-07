#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 3 ]]; then
  echo "Usage: $0 <RANGE_START> <RANGE_END> <ROUTER_IP>" >&2
  exit 2
fi

command -v pihole-FTL >/dev/null || { echo 'pihole-FTL not found' >&2; exit 1; }

for ip in "$@"; do
  if ! [[ $ip =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]]; then
    echo "Invalid IPv4 address: $ip" >&2
    exit 2
  fi
  IFS=. read -r -a octets <<< "$ip"
  for octet in "${octets[@]}"; do
    if (( 10#$octet > 255 )); then
      echo "Invalid IPv4 address: $ip" >&2
      exit 2
    fi
  done
done

cat <<MESSAGE
This will enable Pi-hole DHCP for $1 to $2 (router $3).
Ensure the router's DHCP server is disabled and the Pi-hole host has a static IP.
Press Enter to continue, or Ctrl-C to cancel.
MESSAGE
read -r _
sudo pihole-FTL --config dhcp.start "$1"
sudo pihole-FTL --config dhcp.end "$2"
sudo pihole-FTL --config dhcp.router "$3"
sudo pihole-FTL --config dhcp.active true

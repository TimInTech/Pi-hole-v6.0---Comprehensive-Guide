# DNS over HTTPS, DNS over TLS, and IPv6

Pi-hole filters DNS requests that reach it. A client using another resolver, including DNS over HTTPS (DoH) or DNS over TLS (DoT), can bypass those filters. IPv6 can provide an alternate DNS path when the router advertises a different resolver.

## Check the path first

1. On a client, inspect the DNS servers supplied by DHCP and IPv6 router advertisements (RDNSS or DHCPv6).
2. Query Pi-hole directly with `dig @<pihole-ip> example.com` and compare the client's normal lookup. On the Pi-hole dashboard, check whether the client appears in the query log.
3. Review browser or OS settings named “Secure DNS” or “Private DNS”. A missing query in Pi-hole does not, by itself, prove DoH; cached answers and VPNs also affect the result.
4. On the router, check both IPv4 and IPv6 DNS distribution. A Pi-hole IPv6 address must remain stable and reachable from the clients that receive it.

## Limits of blocking

DoT commonly uses TCP port 853; DoH usually uses HTTPS on TCP port 443. Blocking port 853 at the router may limit standard DoT, but it does not stop DoH or DNS inside a VPN. A rule in the Pi-hole host's `OUTPUT` chain affects that host's own traffic, not traffic forwarded by the router for other clients. Apply network rules only on the gateway handling the relevant traffic, and test both IPv4 and IPv6 paths.

Blocking known resolver domains can help in a managed network, but endpoint lists change, applications can use hard-coded IPs, and some devices may lose connectivity. Test rules with one client group before applying them broadly. Use device or browser policy where you manage the clients.

## Verification

After changing router or device settings, renew the client's network lease and repeat the direct and normal DNS queries. Check the Pi-hole query log, test a known blocked domain, and verify that normal sites still resolve. Keep a way to undo router firewall or DNS changes if clients lose access.

# Router DNS für Pi-hole einrichten

Gib dem Pi-hole-Host eine feste Adresse oder DHCP-Reservierung. Prüfe mit `dig @<pihole-ip> example.com`, dass er DNS-Anfragen beantwortet, bevor du den Router umstellst.

## DNS an Clients verteilen

Bevorzugt verteilt der DHCP-Server im Router die Pi-hole-IP als DNS-Server an die Clients. Je nach Hersteller heißt die Einstellung „Lokaler DNS-Server“, „DNS Server“ oder „DHCP Option 6“. Eine WAN-DNS-Einstellung des Routers betrifft häufig nur dessen eigene Auflösung und ersetzt diese LAN-Einstellung nicht.

Bei aktivem IPv6 prüfe auch DNS-Server in Router Advertisements (RDNSS) und DHCPv6. Ein zusätzlicher externer DNS-Server kann von Clients parallel genutzt werden und Pi-hole umgehen. Wenn du Ausfallsicherheit brauchst, nutze einen zweiten Pi-hole-Server oder plane das Verhalten bei Ausfall bewusst.

## Alternative: Pi-hole als DHCP-Server

Falls der Router keine LAN-DNS-Adresse verteilen kann, kannst du Pi-hole-DHCP nutzen. Plane einen passenden Adressbereich, Gateway und eine stabile Pi-hole-IP. Aktiviere nicht zwei DHCP-Server für dasselbe Netz. Teste danach an einem Client die erhaltene Lease und den DNS-Server. Für Docker-DHCP siehe [Docker-Netzwerkmodi](https://docs.pi-hole.net/docker/dhcp/).

## Prüfung am Client

1. Lease erneuern oder Verbindung kurz trennen und wiederherstellen.
2. Am Client die tatsächlich erhaltenen IPv4- und IPv6-DNS-Server anzeigen.
3. Eine Testanfrage ausführen und im Pi-hole Query Log nachsehen, ob der Client sichtbar ist. Wenn nur die Router-IP sichtbar ist, leitet der Router möglicherweise DNS-Anfragen selbst weiter.

Herstellermenüs ändern sich mit Firmware-Versionen. Nutze für die konkrete Oberfläche die Router-Anleitung. Pi-hole bietet eine [allgemeine Anleitung nach der Installation](https://docs.pi-hole.net/main/post-install/) und [Router-Beispiele](https://docs.pi-hole.net/routers/).

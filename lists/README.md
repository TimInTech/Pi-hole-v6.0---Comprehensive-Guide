# Blocklists

This guide does not ship a recommended third-party blocklist bundle. Start with Pi-hole's defaults, then add a list only when it solves a specific need in your network. Check the list's maintainer, update frequency, scope and false-positive behavior before subscribing.

After changing lists, update gravity with `pihole updateGravity` (or `docker exec pihole pihole updateGravity`) and test the sites you use. Keep a record of custom lists so a migration or rollback is reproducible.

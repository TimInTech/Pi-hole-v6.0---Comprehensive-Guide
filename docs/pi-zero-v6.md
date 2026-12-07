# Pi-hole v6 on small Raspberry Pi devices

A small Pi can serve DNS reliably when storage and query history are kept within the device's limits. Start with Pi-hole's defaults, then change one setting at a time while watching real CPU, memory and storage use.

## Check the bottleneck

```bash
pihole status
free -h
df -h /etc/pihole
sudo journalctl -u pihole-FTL -n 100 --no-pager
```

A slow dashboard can have different causes from slow DNS. Test DNS with `dig @<pi-ip> example.com` before changing FTL settings. Check the SD card or storage health if writes are unusually slow or logs show I/O errors.

## Reduce query history when appropriate

Pi-hole v6 stores query history according to `database.maxDBdays` (default: 91 days). If shorter history is acceptable, set 14 days with:

```bash
sudo pihole-FTL --config database.maxDBdays 14
```

The repository's `scripts/optimize-gui.sh` runs this same change. It does not repair hardware or guarantee a faster UI. Keep blocklists selective and remove only lists that cause a measurable problem. See the [FTL setting reference](https://docs.pi-hole.net/ftldns/configfile/#maxdbdays).

For a Pi Zero W, network and CPU limits are tighter than on a Pi Zero 2 W or newer Raspberry Pi. Check the [official Pi-hole prerequisites](https://docs.pi-hole.net/main/prerequisites/) for current platform support before installing.

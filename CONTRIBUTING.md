# Contributing

Corrections to commands, links, translations and Compose examples are welcome. This repository documents Pi-hole; changes should match the current [official documentation](https://docs.pi-hole.net/) and the files in this repository.

## Before opening a pull request

1. Describe the affected deployment: native Linux, Docker bridge or Docker host network. Include the Pi-hole and Docker image versions when a behavior depends on them.
2. Link the upstream documentation or issue that supports a technical correction. Distinguish a tested fix from a possible workaround.
3. Keep `README.md` and `README.de.md` aligned when changing their shared instructions. Update the detailed guide instead of duplicating long procedures in both READMEs.
4. Check Compose files with `PIHOLE_PASSWORD=test-password docker compose config --quiet` (use `-f examples/<file>.yml` for examples). Run `bash -n` and ShellCheck on each changed shell script. Check local links and Markdown formatting.
5. Do not commit `.env`, passwords, Teleporter archives, query databases or other private network data. Use documentation IPs or sanitized examples.

Open an [issue](https://github.com/TimInTech/Pi-hole-v6.0---Comprehensive-Guide/issues) for a reproducible documentation error, or submit a pull request with the reason and verification performed. Avoid untested claims of universal router support.

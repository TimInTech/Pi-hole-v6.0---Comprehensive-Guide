# Changelog

All notable changes to this project will be documented in this file.

## [Unreleased]

### Documentation and examples

- Reworked English and German quick starts, Docker migration, router DNS, and troubleshooting guidance for Pi-hole v6.
- Repaired the Compose examples and made DHCP opt-in; clarified that the default Unbound image forwards to Cloudflare over TLS.
- Updated helper scripts to use v6 commands and changed database/UI fixes to diagnostics before recovery.
- Added a script reference, replaced empty blocklist placeholders with guidance, and made ShellCheck and Compose validation required CI checks.

## [2026-09-05]

### Changed

- Updated repository to reflect Pi-hole Core v6.1.4, FTL v6.7, Web v6.6, and Docker 2026.07.x.
- Rewrote README for better scannability and inclusion of Docker quickstart.
- Migrated legacy Docker configurations to use modern `FTLCONF_*` environment variables.

### Added

- `docker-compose.yml` and `.env` template in root.
- `MIGRATION.md`, `CONTRIBUTING.md`, and `CHANGELOG.md`.

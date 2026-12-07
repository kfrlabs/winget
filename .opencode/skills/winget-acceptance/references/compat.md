# Compatibility

- Must not degrade: Puppet 8, OpenVox 8, Windows Server versions listed in
  `metadata.json` (`2022`, `2025`, plus best-effort `10`/`11`).
- Windows Server 2019 is best effort / untested; 2016 and earlier are
  unsupported. Do not claim support beyond `metadata.json` + README.
- OpenVox 9 / Puppet 9: prepare evaluation only (separate matrix entry,
  same suite). Do not announce support until the corresponding runs are
  conclusively green, and keep the Puppet 8 / OpenVox 8 gate green.
- After any fix run: `pdk validate`, `pdk test unit` (Puppet 8 + OpenVox 8
  paths where applicable), Pester suites (`spec/pester`), and confirm
  `REFERENCE.md` is fresh
  (`pdk bundle exec puppet strings generate --format markdown`).

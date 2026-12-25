# Changelog

## 1.2.0 — 2026-12-25

- Added **Suite Channel Focus** to the Suite Control component, plus REAPER
  embedded TCP/MCP mixer UIs for Suite Control, Suite Channel Plus, Comp Suite,
  Space Suite, Common Sense EQ, Vocal Suite, Tune Lab, Drum Suite and Mastering
  Suite.
- Expanded the bundle from five plug-ins to ten: added Vocal Suite 0.2.2-alpha.1,
  Tune Lab 0.1.2-alpha.1, Drum Suite 0.9.2-alpha.1 and Mastering Suite 0.6.2.
- Updated Suite Control to 0.13.0 (Suite Channel Plus 0.4.1, Suite Channel Focus
  0.1.0), Comp Suite to 1.4.1, Space Suite to 0.2.1 and Common Sense EQ to
  0.1.6.
- Rebuilt and tested all eight component repositories together; installer
  smoke test now verifies every bundled LV2 and CLAP.

## 1.1.0 — 2026-12-14

- Comp Suite 1.4.0: hardware-style faceplates across all ten models and
  reference-matched compressor tuning (76Blue, 76Black, 2A, 3A, Xpress).
- Suite Control 0.12.0 / Suite Channel Plus 0.4.0: the strip's 76Blue
  compressor gets the same retuned drive, colour and attack behaviour.
- Rebuilt and tested all five plug-ins together against the refreshed
  component commits.

## 1.0.0

- First Suite Bundle: Suite Control 0.11.0, Suite Channel Plus, Comp Suite,
  Space Suite and Common Sense EQ, built from pinned commits and tested
  together.
- One installer for `~/.lv2` / `~/.clap` (or `/usr/local/lib`), with backups,
  `--verify`, `--dry-run` and `--uninstall`.
- Installer and complete corresponding source tarballs, with licences and
  per-component commit manifest.

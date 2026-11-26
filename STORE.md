# Store copy — Gumroad

**Product:** Suite Bundle
**Type:** Digital product (download)
**Price:** Pay what you want, minimum **$14**

## Short description

The whole Suite for Linux in one tested installer — the console, the channel
strip, the compressor, the reverb and the EQ. GPL source included.

## Full description

**Suite Bundle** installs the complete Suite in one step:

- **Suite Control** — SSL-style mix bus (compressor, EQ, summing colour,
  limiter) plus an eight-strip remote surface, insert pages and optional OSC
  transport for REAPER.
- **Suite Channel Plus** — the console channel strip the surface controls.
- **Comp Suite** — 76-style FET and friends, with live gain reduction.
- **Space Suite** — reverb and space.
- **Common Sense EQ** — the 4-band EQ with a live response curve.

All five are built from the same pinned commits, tested together, and installed
with one script. Existing installations are backed up automatically.

**This is a convenience bundle, not a licence gate.** Every plug-in is
GPL-3.0-or-later: the source and the individual repositories are public, and
you can build everything yourself from GitHub. Buying the bundle supports the
work and saves you the build, version-matching and packaging.

### What you get

- `suite-bundle-1.0.0-linux-x86_64.tar.gz` — installer + all five plug-ins
  (LV2 and CLAP) + licences.
- `suite-bundle-1.0.0-source.tar.gz` — complete corresponding source.

### Requirements

- Linux x86_64, Cairo, FreeType, X11.
- CLAP host (REAPER, Bitwig, …) or LV2 host (REAPER, Ardour, …).
- Suite Control and the inserts talk over the peer bus; install all five
  together.

### Install

```sh
tar xzf suite-bundle-1.0.0-linux-x86_64.tar.gz
cd suite-bundle-1.0.0
./install.sh
```

Then rescan plug-ins in your host. `./install.sh --uninstall` removes exactly
what it installed.

### Updates and support

Updates within 1.x are included; download the latest bundle from your Gumroad
library. Support: the email address on this page. Refunds: 14 days, no
questions asked — email me and I’ll sort it.

### Licence

GPL-3.0-or-later. Source: the included archive and the repositories at the
commits in `manifest.json`. No DRM, no activation, no telemetry.

**Pay more if you like it** — the minimum keeps it accessible; anything above
goes straight into development.

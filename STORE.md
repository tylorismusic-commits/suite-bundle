# Store copy — Gumroad

**Product:** Suite Bundle
**Type:** Digital product (download)
**Price:** Pay what you want, minimum **$14**

## Short description

The whole Suite for Linux in one tested installer — console mix bus, two
channel strips, vocal strip and tuner, drum strip, mastering chain, compressor,
reverb and EQ. GPL source included.

## Full description

**Suite Bundle** installs the complete Suite in one step:

- **Suite Control** — SSL-style mix bus (compressor, EQ, summing colour,
  limiter) plus an eight-strip remote surface, insert pages and optional OSC
  transport for REAPER.
- **Suite Channel Plus** — the console channel strip the surface controls.
- **Suite Channel Focus** — Focusrite-console-style channel strip with an
  original four-band EQ, de-esser, gate and THD drive.
- **Comp Suite** — 76-style FET and friends, with live gain reduction.
- **Space Suite** — reverb, delay and modulation.
- **Common Sense EQ** — the 8-band dynamic EQ with a live response curve.
- **EQ Suite** — eight classic equaliser models (Graphic 10, Passive Program,
  suite console EQs, 1073-style, AIR, 88R-style, stepped 3-band and parallel
  passive) with live response curves.
- **Vocal Suite** — ten-stage vocal strip.
- **Tune Lab** — monophonic vocal tuner with live and manual modes.
- **Drum Suite** — complete drum channel strip.
- **Mastering Suite** — fixed-order mastering chain with loudness metering.

All eleven are built from the same pinned commits, tested together, and installed
with one script. REAPER users get embedded TCP/MCP UIs where supported.
Existing installations are backed up automatically.

**This is a convenience bundle, not a licence gate.** Every plug-in is
GPL-3.0-or-later: the source and the individual repositories are public, and
you can build everything yourself from GitHub. Buying the bundle supports the
work and saves you the build, version-matching and packaging.

### What you get

- `suite-bundle-1.3.0-linux-x86_64.tar.gz` — installer + all eleven plug-ins
  (LV2 and CLAP) + licences.
- `suite-bundle-1.3.0-source.tar.gz` — complete corresponding source.

### Requirements

- Linux x86_64, Cairo, FreeType, X11, and Rubber Band Library for Tune Lab.
- CLAP host (REAPER, Bitwig, …) or LV2 host (REAPER, Ardour, …).
- Suite Control and the inserts talk over the peer bus; install the bundle
  together.

### Install

```sh
tar xzf suite-bundle-1.3.0-linux-x86_64.tar.gz
cd suite-bundle-1.3.0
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

# Suite Bundle

The whole Suite for Linux, in one tested installer: **Suite Control**, **Suite
Channel Plus**, **Suite Channel Focus**, **Comp Suite**, **Space Suite**,
**Common Sense EQ**, **EQ Suite**, **Vocal Suite**, **Tune Lab**, **Drum Suite** and
**Mastering Suite** — matching versions, built from pinned commits and tested
together.

![Suite Control in action](docs/suite-control.png)

The plug-ins are GPL-3.0-or-later.  This bundle is a convenience build: the
source and individual builds are available at
<https://github.com/tylorismusic-commits>.

## Install

```sh
tar xzf suite-bundle-1.3.0-linux-x86_64.tar.gz
cd suite-bundle-1.3.0
./install.sh              # ~/.lv2 and ~/.clap
./install.sh --system     # /usr/local/lib/{lv2,clap} (sudo)
./install.sh --dry-run    # show what would be installed
./install.sh --verify     # check the install
./install.sh --uninstall  # remove what this installer added
```

Then rescan plug-ins in your host (REAPER: Preferences → Plug-ins →
Re-scan; Ardour: Plug-in Manager / restart).

Existing installations of the same plug-ins are moved to
`~/.local/share/suite-bundle/backups/<timestamp>/` before being replaced.
The old split LV2 directories (`suite-control.lv2`,
`suite-channel-plus.lv2`) are retired automatically.

## What is installed

```
~/.lv2/suite.lv2                 Suite Control + Suite Channel Plus + Suite Channel Focus
~/.lv2/comp-suite.lv2            Comp Suite
~/.lv2/space-suite.lv2           Space Suite
~/.lv2/common-sense-eq.lv2       Common Sense EQ
~/.lv2/eq-suite.lv2              EQ Suite
~/.lv2/vocal-suite.lv2           Vocal Suite
~/.lv2/tune-lab.lv2              Tune Lab
~/.lv2/drum-suite.lv2            Drum Suite
~/.lv2/mastering-suite.lv2       Mastering Suite

~/.clap/SuiteControl.clap        + .resources
~/.clap/SuiteChannelPlus.clap    + .resources
~/.clap/SuiteChannelFocus.clap   + .resources
~/.clap/CompSuite.clap           + .resources
~/.clap/SpaceSuite.clap          + .resources
~/.clap/CommonSenseEQ.clap       + .resources
~/.clap/EqSuite.clap             + .resources
~/.clap/VocalSuite.clap          + .resources
~/.clap/TuneLab.clap             + .resources
~/.clap/DrumSuite.clap           + .resources
~/.clap/MasteringSuite.clap      + .resources
```

## Requirements

- Linux x86_64, a modern glibc, Cairo, FreeType, X11.
- Rubber Band Library (`librubberband`) and its system dependencies for Tune
  Lab.
- A CLAP host (REAPER, Bitwig, …) or an LV2 host (REAPER, Ardour, …).
- Suite Control's remote surface talks to Suite Channel Plus, Suite Channel
  Focus and the inserts through the peer bus (protocol v6).  Build/install the
  bundle together; mixing dev builds from different protocol revisions will
  show no strips.
- OSC is optional.  In REAPER add an OSC control surface: mode *Configure
  device IP+local port*, device IP `127.0.0.1`, device port = the plug-in's
  receive port (default 9000), local listen = send port (default 8000),
  pattern config `Default.ReaperOSC`.

## Build from source

The bundle pins one commit per component in `bundle.json`:

```sh
./build-linux.sh
```

It uses checkouts next to this repository when present, otherwise clones each
component at its pinned commit, runs the test suites, stages `dist/`, creates
the installer and source tarballs, and performs a clean install/uninstall smoke
test in a temporary `HOME`.  A dirty checkout is refused unless
`SUITE_ALLOW_DIRTY=1` is set (not for releases).

Dev builds: each component repository has its own build/install instructions.
After a peer protocol change, rebuild the bundle together.

## Licence and source

GPL-3.0-or-later.  See `LICENSES/`, `NOTICE` and `SOURCE.txt`.  The complete
corresponding source for the binaries in this bundle is the accompanying
`suite-bundle-1.3.0-source.tar.gz`, also available from the repositories at the
commits listed in `manifest.json`.  There is no DRM, activation or telemetry.

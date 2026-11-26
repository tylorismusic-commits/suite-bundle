#!/usr/bin/env bash
# Suite Bundle installer.
#
#   ./install.sh                 install for the current user (~/.lv2, ~/.clap)
#   ./install.sh --system        install to /usr/local/lib/{lv2,clap} (root)
#   ./install.sh --dry-run       show what would happen
#   ./install.sh --verify        check the installed files
#   ./install.sh --uninstall     remove what this installer put there
#
# Existing plugin directories are moved to a timestamped backup under
# ~/.local/share/suite-bundle/backups before being replaced.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
PAYLOAD="$ROOT/payload"
MANIFEST="$PAYLOAD/manifest.json"

die() { printf 'error: %s\n' "$*" >&2; exit 1; }
say() { printf '%s\n' "$*"; }

[ -f "$MANIFEST" ] || die "payload/manifest.json is missing; unpack the whole bundle"
command -v python3 >/dev/null 2>&1 || die "python3 is required"

VERSION="$(python3 -c 'import json,sys;print(json.load(open(sys.argv[1]))["bundle"])' "$MANIFEST")"

MODE="user"
ACTION="install"
DRY=0
for arg in "$@"; do
  case "$arg" in
    --system) MODE="system" ;;
    --user) MODE="user" ;;
    --dry-run) DRY=1 ;;
    --force) ;;  # kept for compatibility; replacement is always backed up
    --verify) ACTION="verify" ;;
    --uninstall) ACTION="uninstall" ;;
    --help|-h)
      sed -n '2,18p' "$0" | sed 's/^# \{0,1\}//'
      exit 0 ;;
    *) die "unknown option: $arg (try --help)" ;;
  esac
done

if [ "$MODE" = "system" ]; then
  LV2_DIR="/usr/local/lib/lv2"
  CLAP_DIR="/usr/local/lib/clap"
  DATA_DIR="/var/lib/suite-bundle"
  [ "$(id -u)" -eq 0 ] || die "--system needs root (try sudo)"
else
  [ -n "${HOME:-}" ] || die "HOME is not set"
  LV2_DIR="$HOME/.lv2"
  CLAP_DIR="$HOME/.clap"
  DATA_DIR="$HOME/.local/share/suite-bundle"
fi

INSTALLED="$DATA_DIR/installed.txt"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="$DATA_DIR/backups/$STAMP"

run() {
  if [ "$DRY" = 1 ]; then
    printf 'would: %s\n' "$*"
  else
    "$@"
  fi
}

backup_path() {
  local path="$1"
  [ -e "$path" ] || return 0
  say "backing up $(basename "$path")"
  run mkdir -p "$BACKUP_DIR"
  run mv "$path" "$BACKUP_DIR/$(basename "$path")"
}

if [ "$ACTION" = "verify" ]; then
  [ -f "$INSTALLED" ] || die "nothing is installed (no $INSTALLED)"
  failures=0
  while IFS= read -r path; do
    [ -z "$path" ] && continue
    if [ ! -e "$path" ]; then
      printf 'missing: %s\n' "$path"
      failures=$((failures + 1))
    fi
  done <"$INSTALLED"
  lv2_count=$(find "$LV2_DIR" -maxdepth 2 -name manifest.ttl 2>/dev/null | wc -l)
  clap_count=$(find "$CLAP_DIR" -maxdepth 1 -type f -name '*.clap' 2>/dev/null | wc -l)
  say "Suite Bundle $VERSION: $lv2_count LV2 bundles, $clap_count CLAP files"
  [ "$failures" -eq 0 ] || die "$failures installed path(s) are missing"
  say "OK"
  exit 0
fi

if [ "$ACTION" = "uninstall" ]; then
  [ -f "$INSTALLED" ] || die "nothing is installed (no $INSTALLED)"
  while IFS= read -r path; do
    [ -z "$path" ] && continue
    case "$path" in
      "$LV2_DIR"/*|"$CLAP_DIR"/*|"$DATA_DIR"/*) ;;
      *) die "refusing to remove unexpected path: $path" ;;
    esac
    if [ -e "$path" ]; then
      say "removing ${path#"$HOME"/}"
      run rm -rf "$path"
    fi
  done <"$INSTALLED"
  run rm -f "$INSTALLED" "$DATA_DIR/manifest.json" "$DATA_DIR/SOURCE.txt"
  run rm -rf "$DATA_DIR/LICENSES"
  say "Suite Bundle $VERSION removed."
  [ -d "$DATA_DIR/backups" ] &&
    say "Backups are kept in ${DATA_DIR#"$HOME"/}/backups."
  exit 0
fi

# --- install ---------------------------------------------------------------
say "Suite Bundle $VERSION -> $LV2_DIR, $CLAP_DIR"

run mkdir -p "$LV2_DIR" "$CLAP_DIR" "$DATA_DIR"

# Old split bundles (pre-0.9): keep them out of the host's scan.
for legacy in "$LV2_DIR/suite-control.lv2" "$LV2_DIR/suite-channel-plus.lv2"; do
  [ -e "$legacy" ] && backup_path "$legacy"
done

if [ "$DRY" = 0 ]; then : >"$DATA_DIR/.installing"; fi
record() {
  [ "$DRY" = 1 ] && return 0
  printf '%s\n' "$1" >>"$DATA_DIR/.installing"
}

for src in "$PAYLOAD"/lv2/*.lv2; do
  [ -d "$src" ] || continue
  name="$(basename "$src")"
  target="$LV2_DIR/$name"
  backup_path "$target"
  say "installing LV2 $name"
  run cp -a "$src" "$LV2_DIR/"
  record "$target"
done

for src in "$PAYLOAD"/clap/*; do
  [ -e "$src" ] || continue
  name="$(basename "$src")"
  target="$CLAP_DIR/$name"
  backup_path "$target"
  say "installing CLAP $name"
  run cp -a "$src" "$CLAP_DIR/"
  record "$target"
done

if [ "$DRY" = 0 ]; then
  mv "$DATA_DIR/.installing" "$INSTALLED"
  cp "$MANIFEST" "$DATA_DIR/manifest.json"
  cp "$PAYLOAD/SOURCE.txt" "$DATA_DIR/SOURCE.txt"
  rm -rf "$DATA_DIR/LICENSES"
  cp -a "$ROOT/LICENSES" "$DATA_DIR/LICENSES"
fi

say ""
say "Installed. Rescan plug-ins in your host:"
say "  REAPER: Options > Preferences > Plug-ins > Re-scan"
say "  Ardour: use the plug-in manager / restart Ardour"
say ""
say "GPL source and licenses: ${DATA_DIR#"$HOME"/}/SOURCE.txt and LICENSES/"
say "Run '$0 --verify' to check the install."

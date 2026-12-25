#!/usr/bin/env bash
# Build the Suite Bundle release (Linux x86_64).
#
#   ./build-linux.sh              build every component, test, package, smoke-test
#   SUITE_ALLOW_DIRTY=1 ...       allow building from uncommitted checkouts
#
# Local checkouts are used when they exist next to this repository (see
# bundle.json's "repo" entries); otherwise each component is cloned from its
# "url" and checked out at its "ref".  The release is always built from the
# commits recorded in bundle.json.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
BUNDLE="$ROOT/bundle.json"
VERSION="$(python3 -c 'import json,sys;print(json.load(open(sys.argv[1]))["bundle"])' "$BUNDLE")"
PLATFORM="$(python3 -c 'import json,sys;print(json.load(open(sys.argv[1]))["platform"])' "$BUNDLE")"
DIST="$ROOT/dist"
STAGE="$DIST/suite-bundle-$VERSION"
SRC_DIR="$DIST/suite-bundle-$VERSION-source"

if [ -e "$STAGE" ] || [ -e "$SRC_DIR" ]; then
  rm -rf "$STAGE" "$SRC_DIR"
fi
mkdir -p "$DIST" "$STAGE" "$SRC_DIR"

python3 - "$BUNDLE" >"$DIST/components.tsv" <<'PY'
import json, sys
for c in json.load(open(sys.argv[1]))["components"]:
    print("\t".join([c["id"], c["repo"], c["url"], c["ref"]]))
PY

echo "== Suite Bundle $VERSION"

while IFS=$'\t' read -r id repo url ref; do
  src="$ROOT/$repo"
  if [ -d "$src/.git" ]; then
    if [ "${SUITE_ALLOW_DIRTY:-0}" != "1" ] &&
       [ -n "$(git -C "$src" status --porcelain)" ]; then
      echo "error: $id has uncommitted changes; commit them or set SUITE_ALLOW_DIRTY=1" >&2
      exit 1
    fi
  else
    src="$DIST/src/$id"
    rm -rf "$src"
    git clone --quiet --recurse-submodules "$url" "$src"
    git -C "$src" checkout --quiet "$ref"
    git -C "$src" submodule update --init --recursive --quiet
  fi
  printf '%s\n' "$src" >"$DIST/.src-$id"
  echo "-- $id @ $(git -C "$src" rev-parse --short HEAD)"
  cmake -S "$src" -B "$src/build" -DCMAKE_BUILD_TYPE=Release >/dev/null
  cmake --build "$src/build" -j"$(nproc)" >/dev/null
  if ! ctest --test-dir "$src/build" --output-on-failure 2>&1 | tail -4; then
    echo "error: tests failed for $id" >&2
    exit 1
  fi
done <"$DIST/components.tsv"

python3 - "$ROOT" "$BUNDLE" "$STAGE" "$VERSION" <<'PY'
import json, shutil, subprocess, sys, datetime
from pathlib import Path

root, bundle_path, stage, version = (Path(sys.argv[1]), Path(sys.argv[2]),
                                     Path(sys.argv[3]), sys.argv[4])
cfg = json.loads(bundle_path.read_text())
payload = stage / "payload"
(payload / "lv2").mkdir(parents=True, exist_ok=True)
(payload / "clap").mkdir(parents=True, exist_ok=True)

def git(src, *args):
    return subprocess.check_output(["git", "-C", str(src), *args]).decode().strip()

components = []
for c in cfg["components"]:
    src = Path((root / "dist" / f".src-{c['id']}").read_text().strip())
    version_file = src / "VERSION"
    if version_file.exists():
        cver = version_file.read_text().strip()
    else:
        cver = git(src, "describe", "--tags", "--always", "--dirty")
    commit = git(src, "rev-parse", "HEAD")
    for a in c.get("lv2", []):
        dst = payload / "lv2" / a["dst"]
        if dst.exists():
            shutil.rmtree(dst)
        shutil.copytree(src / a["src"], dst, symlinks=True)
    for p in c.get("clap", []):
        s = src / p
        d = payload / "clap" / s.name
        if d.is_dir():
            shutil.rmtree(d)
        elif d.exists():
            d.unlink()
        if s.is_dir():
            shutil.copytree(s, d, symlinks=True)
        else:
            shutil.copy2(s, d)
    components.append({
        "id": c["id"], "name": c["name"], "version": cver,
        "commit": commit, "url": c["url"], "license": c["license"],
    })

built = datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
manifest = {
    "name": cfg["name"], "bundle": version,
    "peerProtocol": cfg["peerProtocol"], "platform": cfg["platform"],
    "built": built, "components": components,
}
(payload / "manifest.json").write_text(json.dumps(manifest, indent=2) + "\n")
(stage / "manifest.json").write_text(json.dumps(manifest, indent=2) + "\n")

lines = [f"{cfg['name']} {version} — corresponding source", "",
         "The source code for every binary in this bundle is available at the",
         "repositories and commits below, and in the source archive distributed",
         "with this product (suite-bundle-%s-source.tar.gz)." % version, ""]
for c in components:
    lines.append(f"{c['name']} ({c['id']})")
    lines.append(f"  {c['url']}")
    lines.append(f"  commit {c['commit']}  version {c['version']}")
    lines.append(f"  license {c['license']}")
    lines.append("")
lines += [
    "Build instructions are in each repository's README and in this bundle's",
    "README.md.  The complete corresponding source is included alongside the",
    "installer download, so no separate written offer is required.",
    "",
    f"Built {built}.",
    "",
]
(payload / "SOURCE.txt").write_text("\n".join(lines))
(stage / "SOURCE.txt").write_text("\n".join(lines))

lic = stage / "LICENSES"
lic.mkdir(exist_ok=True)
shutil.copy2(Path((root / "dist" / ".src-suite-control").read_text().strip()) /
             "LICENSE", lic / "GPL-3.0.txt")
ofl = payload / "lv2" / "suite.lv2" / "OFL.txt"
if ofl.exists():
    shutil.copy2(ofl, lic / "OFL-1.1-Jost.txt")
for name in ("install.sh", "NOTICE", "README.md", "STORE.md"):
    p = root / name
    if p.exists():
        shutil.copy2(p, stage / name)
(stage / "install.sh").chmod(0o755)
print("staged", stage)
PY

# Source archive: git archive of every component at its pinned commit.
while IFS=$'\t' read -r id _repo _url _ref; do
  src="$(cat "$DIST/.src-$id")"
  git -C "$src" archive --format=tar.gz --prefix="$id/" \
    -o "$SRC_DIR/$id.tar.gz" HEAD
done <"$DIST/components.tsv"
cp "$STAGE/SOURCE.txt" "$STAGE/manifest.json" "$SRC_DIR/"
cp -a "$STAGE/LICENSES" "$SRC_DIR/"
tar -czf "$DIST/suite-bundle-$VERSION-source.tar.gz" -C "$DIST" \
  "suite-bundle-$VERSION-source"
tar -czf "$DIST/suite-bundle-$VERSION-$PLATFORM.tar.gz" -C "$DIST" \
  "suite-bundle-$VERSION"
(cd "$DIST" && sha256sum "suite-bundle-$VERSION-$PLATFORM.tar.gz" \
  "suite-bundle-$VERSION-source.tar.gz" >SHA256SUMS)

echo "== smoke test (temporary HOME)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
HOME="$TMP" "$STAGE/install.sh" --user >/dev/null
test -f "$TMP/.lv2/suite.lv2/manifest.ttl"
test -f "$TMP/.lv2/comp-suite.lv2/manifest.ttl"
test -f "$TMP/.lv2/space-suite.lv2/manifest.ttl"
test -f "$TMP/.lv2/common-sense-eq.lv2/manifest.ttl"
test -f "$TMP/.lv2/eq-suite.lv2/manifest.ttl"
test -f "$TMP/.lv2/vocal-suite.lv2/manifest.ttl"
test -f "$TMP/.lv2/tune-lab.lv2/manifest.ttl"
test -f "$TMP/.lv2/drum-suite.lv2/manifest.ttl"
test -f "$TMP/.lv2/mastering-suite.lv2/manifest.ttl"
test -x "$TMP/.clap/SuiteControl.clap"
test -x "$TMP/.clap/SuiteChannelPlus.clap"
test -x "$TMP/.clap/SuiteChannelFocus.clap"
test -d "$TMP/.clap/SuiteChannelFocus.resources"
test -x "$TMP/.clap/CompSuite.clap"
test -x "$TMP/.clap/SpaceSuite.clap"
test -x "$TMP/.clap/CommonSenseEQ.clap"
test -x "$TMP/.clap/EqSuite.clap"
test -d "$TMP/.clap/EqSuite.resources"
test -x "$TMP/.clap/VocalSuite.clap"
test -x "$TMP/.clap/TuneLab.clap"
test -x "$TMP/.clap/DrumSuite.clap"
test -x "$TMP/.clap/MasteringSuite.clap"
HOME="$TMP" "$STAGE/install.sh" --verify >/dev/null
HOME="$TMP" "$STAGE/install.sh" --uninstall >/dev/null
test ! -e "$TMP/.lv2/suite.lv2"
test ! -e "$TMP/.lv2/eq-suite.lv2"
test ! -e "$TMP/.lv2/mastering-suite.lv2"
test ! -e "$TMP/.clap/EqSuite.clap"
test ! -e "$TMP/.clap/SuiteControl.clap"
test ! -e "$TMP/.clap/SuiteChannelFocus.clap"
test ! -e "$TMP/.clap/MasteringSuite.clap"

echo
echo "ready:"
ls -lh "$DIST/suite-bundle-$VERSION-$PLATFORM.tar.gz" \
  "$DIST/suite-bundle-$VERSION-source.tar.gz"
cat "$DIST/SHA256SUMS"

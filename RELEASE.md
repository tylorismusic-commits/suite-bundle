# Release checklist

1. Commit and tag every component repo and make sure its tests pass.
2. Update `bundle.json` with the new component tags/commits and version.
3. Run `./build-linux.sh` from a clean working tree (no
   `SUITE_ALLOW_DIRTY`). It builds, tests, packages, and smoke-tests the
   install/uninstall in a temporary `HOME`.
4. Check `dist/SHA256SUMS`, `payload/manifest.json` and `SOURCE.txt`.
5. Tag the bundle: `git tag v1.2.0 && git push --tags`.
6. Upload `suite-bundle-<version>-linux-x86_64.tar.gz` and
   `suite-bundle-<version>-source.tar.gz` to the GitHub release and the Gumroad
   product, and update `STORE.md` copy.
7. Verify the downloaded archive with `sha256sum -c` and `./install.sh --verify`.

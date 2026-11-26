# Release checklist — 1.0.0

1. Confirm every component is committed and clean; update `ref` in
   `bundle.json` if any component moved since the last build.
2. `./build-linux.sh` — runs all five test suites, stages `dist/`, builds the
   installer and source tarballs, and smoke-tests install/verify/uninstall in a
   temporary HOME.
3. Check `dist/SHA256SUMS`; attach both tarballs to the Gumroad product.
4. Gumroad: digital product, **pay what you want, minimum $14**, description
   from `STORE.md`, files:
   - `suite-bundle-1.0.0-linux-x86_64.tar.gz`
   - `suite-bundle-1.0.0-source.tar.gz`
5. Download the uploaded files once and repeat the install/verify/uninstall on
   a clean user account.
6. Publish `suite-control` on GitHub (it currently has no remote) or keep the
   bundled source archive as the canonical source; the URLs in `SOURCE.txt`
   should resolve.
7. Tag the bundle: `git tag v1.0.0 && git push --tags`.
8. Announce; link the free GitHub builds alongside the paid bundle.

## Post-release

- Keep 1.x updates free; rebuild the bundle from new pinned commits.
- After any peer protocol bump, update `peerProtocol` and rebuild all five.
- macOS: not in this bundle yet; the AU/clap-wrapper port is separate.

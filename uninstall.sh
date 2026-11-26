#!/usr/bin/env bash
# Remove the Suite Bundle using the manifest written by install.sh.
exec "$(cd "$(dirname "$0")" && pwd)/install.sh" --uninstall "$@"

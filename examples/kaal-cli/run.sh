#!/usr/bin/env bash
# Run the kaal CLI: ./run.sh <command> [args...]
#
# `-L` puts the library (../../src) and the facet checkout on the import path.
# FACET_DIR picks another facet; it defaults to the sibling checkout ../facet
# next to the repos root, which is where this workspace keeps it.
set -euo pipefail
cd "$(dirname "$0")"
ROOT="$(cd ../.. && pwd)"
FACET_DIR="${FACET_DIR:-$ROOT/../facet}"
[ -f "$FACET_DIR/facet.crush" ] || { echo "run: no facet.crush in $FACET_DIR (set FACET_DIR=)" >&2; exit 1; }
exec "${CRUSH:-crush}" run -L "$ROOT/src" -L "$FACET_DIR" main.crush -- "$@"

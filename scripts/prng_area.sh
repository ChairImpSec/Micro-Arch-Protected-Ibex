#!/usr/bin/env bash
# Reproduce the PRNG (Trivium) area result. Pass --run to re-synthesize first.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(dirname "$HERE")"
if [[ "${1:-}" == "--run" ]]; then
    shift
    ( cd "$ROOT/PRNG-Synth" && ./start_synthesis_trivium.sh )
fi
python3 "$HERE/prng_area.py" "$@"

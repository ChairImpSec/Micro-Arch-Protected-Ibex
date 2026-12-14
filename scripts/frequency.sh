#!/usr/bin/env bash
# Reproduce Section 5.2 (285 MHz ours / 400 MHz baseline).
# Pass --run to re-synthesize ours (3.5 ns) and the baseline (2.5 ns).
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(dirname "$HERE")"
if [[ "${1:-}" == "--run" ]]; then
    shift
    "$ROOT/Synopsys/start_synthesis.sh"
    ( cd "$HERE" && dc_shell -64bit -f syn_baseline.tcl )
fi
python3 "$HERE/frequency.py" "$@"

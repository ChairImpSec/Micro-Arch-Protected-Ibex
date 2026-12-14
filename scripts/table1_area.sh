#!/usr/bin/env bash
# Reproduce Table 1 (area comparison) from the committed reports.
# Pass --run to re-synthesize ours first (requires dc_shell + Nangate).
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(dirname "$HERE")"
if [[ "${1:-}" == "--run" ]]; then
    shift
    "$ROOT/Synopsys/start_synthesis.sh"       # vivado_wrapper
    "$ROOT/Synopsys/start_synthesis.sh" cpu   # vivado_cpu
fi
python3 "$HERE/table1_area.py" "$@"

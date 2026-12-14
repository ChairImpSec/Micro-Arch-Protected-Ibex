#!/usr/bin/env bash
# Reproduce Figure 7(d): PROLEAD 1st-order evaluation of the compact firmware.
#
# Requires the extended PROLEAD fork (PROLEAD=/path/to/prolead) and a
# calibrated Prolead/config_compact.json (start from config_compact.template.json).
#
#   ./scripts/fig7d_prolead.sh --cycles 0:2000 [--probe '(.*wb_stage_i.*)']
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(dirname "$HERE")"

if [[ -z "${PROLEAD:-}" ]]; then
    echo "Blocked: set PROLEAD to the extended PROLEAD executable." >&2
    echo "See Prolead/README.md (the fork will be published on GitHub)." >&2
    exit 2
fi
if [[ ! -f "$ROOT/Prolead/config_compact.json" ]]; then
    echo "Blocked: Prolead/config_compact.json is missing." >&2
    echo "Copy config_compact.template.json and calibrate clock_cycles/probe_placement." >&2
    exit 2
fi

LIB="$ROOT/Prolead/default_library.json"
BAK="$(mktemp)"
cp "$LIB" "$BAK"
trap 'cp "$BAK" "$LIB"; rm -f "$BAK"' EXIT
python3 "$ROOT/Prolead/update_library.py" "$ROOT/firmware/compact/firmware.mem" --words 8192

mkdir -p "$HERE/results"
python3 "$HERE/prolead_sweep.py" --prolead "$PROLEAD" "$@"
python3 "$HERE/plot_fig7d.py" "$HERE/results/prolead_compact.csv"

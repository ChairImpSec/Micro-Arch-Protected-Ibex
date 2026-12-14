#!/usr/bin/env bash
# Minimal PROLEAD sanity check for Prolead/default_library.json and
# Prolead/config_sanity.json (the AES config with only 64 simulations).
#
#   PROLEAD=prolead/result/bin/prolead ./scripts/prolead_sanity.sh
#
# It keeps the paper's cycle window (6650-6651) and probe placement
# (.*wb_stage_i.*); only number_of_simulations is reduced to 64.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(dirname "$HERE")"
PROLEAD="${PROLEAD:-$ROOT/prolead/result/bin/prolead}"
if [[ ! -x "$PROLEAD" ]]; then
    echo "PROLEAD binary not found at $PROLEAD" >&2
    echo "Build the fork (nix build in prolead/) or set PROLEAD=/path/to/prolead." >&2
    exit 1
fi
OUT="${1:-/tmp/prolead_sanity}"
rm -rf "$OUT"; mkdir -p "$OUT"
"$PROLEAD" \
    -l "$ROOT/Prolead/default_library.json" -n NANG45 \
    -d "$ROOT/Synopsys/GATE/vivado_wrapper_mapped.v" -m vivado_wrapper \
    -c "$ROOT/Prolead/config_sanity.json" -r "$OUT" -p hardware

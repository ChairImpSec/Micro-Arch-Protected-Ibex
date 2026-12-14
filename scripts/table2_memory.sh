#!/usr/bin/env bash
# Reproduce Table 2 (memory area) from the committed PRNG-Synth summaries.
# Pass --run to re-run the PRNG-Synth synthesis/OpenRAM flows first.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(dirname "$HERE")"
if [[ "${1:-}" == "--run" ]]; then
    shift
    ( cd "$ROOT/PRNG-Synth" && ./start_synthesis_coco_ram_batch.sh \
        && ./start_synthesis_coco_ram_32k_64k.sh \
        && ( cd OPENRAM && ./run_openram_batch.sh ) )
fi
python3 "$HERE/table2_memory.py" "$@"

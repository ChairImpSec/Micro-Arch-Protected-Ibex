#!/usr/bin/env bash
# Reproduce every non-SCA result of the paper that is scriptable here.
#
#   ./scripts/reproduce_all.sh            # from committed reports (fast)
#   ./scripts/reproduce_all.sh --run      # re-run the syntheses (slow, needs DC)
#
# Figure 7(d) (PROLEAD) is not run here; it needs the PROLEAD fork and a
# calibrated compact config (see scripts/README.md).
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RUN="${1:-}"
ARGS=()
[ "$RUN" = "--run" ] && ARGS=(--run)
OUT="$HERE/results"
mkdir -p "$OUT"

echo "=============================================================="
echo "Table 1: area comparison"
echo "=============================================================="
"$HERE/table1_area.sh" "${ARGS[@]}" | tee "$OUT/table1_area.md"

echo
echo "=============================================================="
echo "Table 2: memory area (um^2/bit)"
echo "=============================================================="
"$HERE/table2_memory.sh" "${ARGS[@]}" | tee "$OUT/table2_memory.md"

echo
echo "=============================================================="
echo "PRNG area (Trivium)"
echo "=============================================================="
"$HERE/prng_area.sh" "${ARGS[@]}" | tee "$OUT/prng_area.txt"

echo
echo "=============================================================="
echo "Frequency (Section 5.2)"
echo "=============================================================="
"$HERE/frequency.sh" "${ARGS[@]}" | tee "$OUT/frequency.txt"

echo
echo "Results written to $OUT/"

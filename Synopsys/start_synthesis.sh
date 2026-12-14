#!/usr/bin/env bash
# Copyright (c) 2026 Niels Wieser, TU Darmstadt
# SPDX-License-Identifier: MIT
#
# Run Design Compiler on the micro-architecturally protected Ibex.
#
#   ./start_synthesis.sh          # full system: vivado_wrapper
#   ./start_synthesis.sh cpu      # CPU only:    vivado_cpu
#
# The Nangate 45 nm library must be available. Set NANGATE_DIR or edit
# .synopsys_dc.setup. The library is not part of this repository.

set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO="$(dirname "$HERE")"

TOP="${1:-wrapper}"
case "$TOP" in
    wrapper) ENTRY="syn.tcl";     LOG="RPT/dc_shell_wrapper.log" ;;
    cpu)     ENTRY="syn_cpu.tcl"; LOG="RPT/dc_shell_cpu.log" ;;
    *)
        echo "usage: $0 [wrapper|cpu]" >&2
        exit 2
        ;;
esac

if ! command -v dc_shell >/dev/null 2>&1; then
    echo "error: dc_shell not found in PATH (source the Design Compiler environment first)" >&2
    exit 1
fi

if [ ! -f "$REPO/ibex_sources.tcl" ]; then
    echo "ibex_sources.tcl not found, generating it with generate_rtl.sh ..."
    ( cd "$REPO" && ./generate_rtl.sh )
fi

mkdir -p "$HERE"/{RPT,GATE,DB,SDC,TIM,WORK}
cd "$HERE"

echo "Synthesizing top: $TOP ($ENTRY)"
echo "NANGATE_DIR: ${NANGATE_DIR:-<default from .synopsys_dc.setup>}"
dc_shell -64bit -f "$ENTRY" 2>&1 | tee "$LOG"

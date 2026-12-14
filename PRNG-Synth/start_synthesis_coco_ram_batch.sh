#!/usr/bin/env bash
# Batch job for the CoCo data-memory column of the memory comparison table:
# synthesizes coco-ibex's secure data memory (ram_1p_secure.v, partially
# one-hot: 8-word one-hot blocks + registered block select) and its
# port-matched unprotected counterpart (ram_1p.v) at 1 kbit, 4 kbit and
# 16 kbit. Both RTL files are taken verbatim from isec-tugraz/coco-ibex
# (shared/rtl/, commit pinned in their header comment).
#
# This replaces the earlier "CoCo" data point (CoCo_SecureMemory = the
# coco-ibex *register file*), which is not CoCo's data memory.
#
# 1 Mbit is EXCLUDED here (expected to run long, cf. ff_mem_1Mbit) - use
# ./start_synthesis_coco_ram_1Mbit.sh for that. Do not run both at the same
# time: both scripts wipe SYN/DB, SYN/SDC, SYN/TIM and SYN/WORK between steps.
#
# Usage: ./start_synthesis_coco_ram_batch.sh
# Progress/results per step: SYN/dc_shell_script_<design>.log
# Final summary (um^2/bit and GE/bit per design): SYN/coco_ram_batch_summary.txt

set -u
if ! command -v dc_shell >/dev/null; then
    echo "dc_shell not on PATH - run inside nix-shell shell.nix on build machine (DC W-2024.09-SP2)" >&2
    exit 1
fi
cp .synopsys_dc_ngate45.setup .synopsys_dc.setup

DESIGNS="${DESIGNS:-ram1p_1k coco_ram_1k ram1p_4k coco_ram_4k ram1p_16k coco_ram_16k}"

for DESIGN in $DESIGNS; do
    echo "=============================================================="
    echo "Starting DESIGN=$DESIGN at $(date)"
    echo "=============================================================="

    rm -rf SYN/DB/*
    rm -rf SYN/SDC/*
    rm -rf SYN/TIM/*
    rm -rf SYN/WORK/*

    dc_shell -64bit -x "set DESIGN $DESIGN" -f SYN/BIN/syn.tcl \
        | tee "SYN/dc_shell_script_${DESIGN}.log"

    echo "Finished DESIGN=$DESIGN at $(date)"
done

echo "=============================================================="
echo "All runs attempted. Building summary..."
echo "=============================================================="

SUMMARY="${SUMMARY:-SYN/coco_ram_batch_summary.txt}"
{
    echo "CoCo RAM batch synthesis summary - $(date)"
    echo "design,top_label,bits,total_area_um2,nand2_area_um2,um2_per_bit,total_ge,ge_per_bit"

    declare -A BITS=([1k]=1024 [4k]=4096 [16k]=16384 [32k]=32768 [64k]=65536 [1Mbit]=1048576)

    for DESIGN in $DESIGNS; do
        SIZE=${DESIGN##*_}
        case $DESIGN in
            coco_ram_*) TOP=CoCo_ram_1p_secure_${SIZE} ;;
            ram1p_*)    TOP=CoCo_ram_1p_${SIZE} ;;
        esac
        BITS_N=${BITS[$SIZE]}
        AREA_RPT="SYN/RPT/${TOP}_mapped_area.rpt"
        NAND_RPT="SYN/RPT/${TOP}_mapped_nand_area.rpt"

        if [ ! -f "$AREA_RPT" ] || [ ! -f "$NAND_RPT" ]; then
            echo "$DESIGN,$TOP,$BITS_N,MISSING,MISSING,MISSING,MISSING,MISSING"
            continue
        fi

        TOTAL_AREA=$(grep "^Total cell area:" "$AREA_RPT" | awk '{print $NF}')
        NAND_AREA=$(awk '{print $1}' "$NAND_RPT")

        if [ -z "$TOTAL_AREA" ] || [ -z "$NAND_AREA" ]; then
            echo "$DESIGN,$TOP,$BITS_N,PARSE_ERROR,PARSE_ERROR,PARSE_ERROR,PARSE_ERROR,PARSE_ERROR"
            continue
        fi

        awk -v d="$DESIGN" -v t="$TOP" -v a="$TOTAL_AREA" -v n="$NAND_AREA" -v b="$BITS_N" \
            'BEGIN { printf "%s,%s,%d,%s,%s,%.4f,%.4f,%.4f\n", d, t, b, a, n, a/b, a/n, a/n/b }'
    done
} | tee "$SUMMARY"

echo "Summary written to $SUMMARY"

#!/usr/bin/env bash
# Batch job for the memory GE/bit comparison table: runs every DC synthesis
# needed to fill out the "insecure" (FF_Memory_Generic) and "CoCo"
# (CoCo_SecureMemory) columns at 1 kbit, 4 kbit and 16 kbit.
#
# 1 MB (ff_mem_1mb) is deliberately EXCLUDED here - it's already running
# standalone (start_synthesis_ff_mem_1mb.sh) and expected to take days.
# Including it here would also actively break that run: this script wipes
# SYN/DB, SYN/SDC, SYN/TIM, SYN/WORK between steps, which the standalone
# 1MB job is still using. Once that run finishes, its numbers can be
# folded into SYN/memory_batch_summary.txt by hand (or by re-running this
# script with ff_mem_1mb added back in, once nothing else is using those
# directories).
#
# NOTE on CoCo: the coco-ibex secure register file's one-hot read/write
# scheme is architecturally a 32-entry (RISC-V register file) design - the
# CoCo paper itself notes one-hot encoding "does not scale well with
# larger address spaces" and uses a different (partially one-hot) scheme
# for larger data memory, whose RTL we don't have. So coco_mem only runs
# once, at 1 kbit (1024 bits) - there is no meaningful "CoCo at 4k/16k/1MB"
# to synthesize with the RTL in this project.
#
# Usage: ./start_synthesis_memory_batch.sh
# Progress/results per step: SYN/dc_shell_script_<design>.log
# Final summary (GE/bit per design): SYN/memory_batch_summary.txt

set -u
cp .synopsys_dc_ngate45.setup .synopsys_dc.setup

DESIGNS="coco_mem ff_mem_1k ff_mem_4k ff_mem_16k"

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

SUMMARY="SYN/memory_batch_summary.txt"
{
    echo "Memory batch synthesis summary - $(date)"
    echo "design,top_label,bits,total_area_um2,nand2_area_um2,total_ge,ge_per_bit"

    declare -A BITS=(
        [coco_mem]=1024
        [ff_mem_1k]=1024
        [ff_mem_4k]=4096
        [ff_mem_16k]=16384
    )
    declare -A LABEL=(
        [coco_mem]=CoCo_SecureMemory
        [ff_mem_1k]=FF_Memory_Generic_1k
        [ff_mem_4k]=FF_Memory_Generic_4k
        [ff_mem_16k]=FF_Memory_Generic_16k
    )

    for DESIGN in $DESIGNS; do
        TOP=${LABEL[$DESIGN]}
        BITS_N=${BITS[$DESIGN]}
        AREA_RPT="SYN/RPT/${TOP}_mapped_area.rpt"
        NAND_RPT="SYN/RPT/${TOP}_mapped_nand_area.rpt"

        if [ ! -f "$AREA_RPT" ] || [ ! -f "$NAND_RPT" ]; then
            echo "$DESIGN,$TOP,$BITS_N,MISSING,MISSING,MISSING,MISSING"
            continue
        fi

        TOTAL_AREA=$(grep "^Total cell area:" "$AREA_RPT" | awk '{print $NF}')
        NAND_AREA=$(awk '{print $1}' "$NAND_RPT")

        if [ -z "$TOTAL_AREA" ] || [ -z "$NAND_AREA" ]; then
            echo "$DESIGN,$TOP,$BITS_N,PARSE_ERROR,PARSE_ERROR,PARSE_ERROR,PARSE_ERROR"
            continue
        fi

        GE=$(python3 -c "print(f'{${TOTAL_AREA}/${NAND_AREA}:.4f}')")
        GE_PER_BIT=$(python3 -c "print(f'{(${TOTAL_AREA}/${NAND_AREA})/${BITS_N}:.4f}')")

        echo "$DESIGN,$TOP,$BITS_N,$TOTAL_AREA,$NAND_AREA,$GE,$GE_PER_BIT"
    done
} | tee "$SUMMARY"

echo "Summary written to $SUMMARY"

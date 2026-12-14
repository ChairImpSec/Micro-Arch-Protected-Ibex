#!/usr/bin/env bash
# 1 Mbit (32768 x 32) points for the CoCo data-memory column: coco-ibex's
# ram_1p_secure (a=3, b=12) and the unprotected ram_1p (Depth=32768).
# Kept separate from start_synthesis_coco_ram_batch.sh because it is
# expected to run long (cf. ff_mem_1Mbit). Do not run concurrently with any
# other synthesis script (shared SYN/DB, SDC, TIM, WORK directories).
#
# Reuses the batch script with only the 1 Mbit designs and a separate
# summary file (SYN/coco_ram_1Mbit_summary.txt).
DESIGNS="ram1p_1Mbit coco_ram_1Mbit" SUMMARY="SYN/coco_ram_1Mbit_summary.txt" exec ./start_synthesis_coco_ram_batch.sh

#!/usr/bin/env bash
# 32 kbit (1024 x 32) and 64 kbit (2048 x 32) points for the CoCo
# data-memory column: coco-ibex's ram_1p_secure (a=3, b=7 / b=8) and the
# unprotected ram_1p (Depth=1024 / 2048). Replaces the 1 Mbit points
# (start_synthesis_coco_ram_1Mbit.sh), which take too long, and lies closer
# to the FF-vs-SRAM break-even sizes. Do not run concurrently with any other
# synthesis script (shared SYN/DB, SDC, TIM, WORK directories).
#
# Reuses the batch script with only these designs and a separate summary
# file (SYN/coco_ram_32k_64k_summary.txt).
DESIGNS="ram1p_32k coco_ram_32k ram1p_64k coco_ram_64k" SUMMARY="SYN/coco_ram_32k_64k_summary.txt" exec ./start_synthesis_coco_ram_batch.sh

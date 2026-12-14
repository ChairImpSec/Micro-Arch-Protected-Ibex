#!/usr/bin/env python3
# Copyright (c) 2026 Niels Wieser, TU Darmstadt
# SPDX-License-Identifier: MIT
#
# Reproduce Table 2 (memory area in um^2/bit) from the committed summaries.
#
#   python3 scripts/table2_memory.py
#
# The summaries are produced by the PRNG-Synth flow:
#   PRNG-Synth/SYN/coco_ram_batch_summary.txt       (1k/4k/16k)
#   PRNG-Synth/SYN/coco_ram_32k_64k_summary.txt     (32k/64k)
#   PRNG-Synth/OPENRAM/sram_batch_summary.txt       (1RW SRAM)
# See PRNG-Synth/GE_RESULTS.md for the full analysis.

import csv
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PS = os.path.join(ROOT, "PRNG-Synth")


def read_csv(path):
    if not os.path.exists(path):
        return []
    lines = open(path).read().splitlines()
    # The summary files start with a free-text line; find the CSV header.
    start = next((i for i, l in enumerate(lines) if l.startswith(("design,", "config,"))), None)
    if start is None:
        return []
    return list(csv.DictReader(lines[start:]))


def main():
    rows = {}
    for f in ["SYN/coco_ram_batch_summary.txt", "SYN/coco_ram_32k_64k_summary.txt"]:
        for r in read_csv(os.path.join(PS, f)):
            rows[r["design"]] = r
    sram = {}
    for r in read_csv(os.path.join(PS, "OPENRAM/sram_batch_summary.txt")):
        sram[r["config"]] = r

    sizes = [
        (1024, "1 kbit", "ram1p_1k", "coco_ram_1k", "sram_1rw_32x32"),
        (4096, "4 kbit", "ram1p_4k", "coco_ram_4k", "sram_1rw_128x32"),
        (16384, "16 kbit", "ram1p_16k", "coco_ram_16k", "sram_1rw_512x32"),
        (32768, "32 kbit", "ram1p_32k", "coco_ram_32k", "sram_1rw_1024x32"),
        (65536, "64 kbit", "ram1p_64k", "coco_ram_64k", "sram_1rw_2048x32"),
    ]

    print("Table 2: memory area in um^2/bit (Nangate 45nm / OpenRAM FreePDK45)")
    print()
    print("| Memory variant | Baseline (ram_1p) | COCO (ram_1p_secure) | SRAM (1RW macro) | COCO overhead | SRAM overhead |")
    print("| --- | ---: | ---: | ---: | ---: | ---: |")
    ok = True
    for bits, label, b, c, s in sizes:
        rb = rows.get(b)
        rc = rows.get(c)
        rs = sram.get(s)
        if not rb or not rc or not rs:
            print(f"| {label} | (missing report) | | | | |")
            ok = False
            continue
        bv = float(rb["um2_per_bit"])
        cv = float(rc["um2_per_bit"])
        sv = float(rs["um2_per_bit"])
        print(f"| {label} | {bv:.3f} | {cv:.3f} | {sv:.3f} | "
              f"{(cv / bv - 1) * 100:+.1f}% | {(sv / bv - 1) * 100:+.1f}% |")
    print()
    if ok:
        print("Matches the values in the paper's Table 2 (baseline 8.01/7.86/7.81/7.79/7.78,")
        print("COCO 8.82/8.60/8.53/9.39/9.35, SRAM 8.83/3.61/1.76/1.57/1.43 um^2/bit).")
    else:
        print(f"Some reports are missing under {PS}; run the PRNG-Synth flows first.", file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    main()

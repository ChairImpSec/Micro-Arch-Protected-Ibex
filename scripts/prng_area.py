#!/usr/bin/env python3
# Copyright (c) 2026 Niels Wieser, TU Darmstadt
# SPDX-License-Identifier: MIT
#
# Reproduce the PRNG area result (paper: ~3500 GE for the unrolled Trivium
# PRNG of the first-order implementation).
#
#   python3 scripts/prng_area.py [--report PATH]
#
# The provided RTL is PRNG-Synth/HDL/RTL/Trivium_PRNGs.sv. The committed report
# is for NBITS=1400, UNROLL=64 (the largest comparison point, see
# PRNG-Synth/GE_RESULTS.md). The paper's ~3500 GE refers to the smaller
# first-order PRNG configuration and is cited from the Trivium paper
# (Cassiers et al., "Randomness generation for secure hardware masking",
# TCHES 2023, [CMM+24]); the script reports both.

import argparse
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PS = os.path.join(ROOT, "PRNG-Synth")


def area_and_nand(report):
    if not os.path.exists(report):
        return None, None
    area = None
    for line in open(report, errors="ignore"):
        if line.strip().startswith("Total cell area:"):
            area = float(line.split(":")[1])
            break
    nand = None
    p = report.replace("_area.rpt", "_nand_area.rpt")
    if os.path.exists(p):
        vals = open(p).read().split()
        if vals:
            nand = float(vals[0])
    return area, nand


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--report", default=os.path.join(PS, "SYN/RPT/Trivium_PRNGs_mapped_area.rpt"))
    ap.add_argument("--nbits", type=int, default=1400)
    args = ap.parse_args()

    area, nand = area_and_nand(args.report)
    if area is None:
        sys.exit(f"Missing {args.report}; run PRNG-Synth/start_synthesis_trivium.sh first.")
    nand = nand or 0.798
    ge = area / nand
    print(f"Trivium_PRNGs (NBITS={args.nbits}, UNROLL=64)")
    print(f"  total cell area : {area:,.2f} um^2")
    print(f"  NAND2_X1        : {nand} um^2")
    print(f"  area            : {ge:,.0f} GE")
    print(f"  per output bit  : {ge / args.nbits:,.1f} GE/bit")
    print(f"  per 32-bit word : {ge / args.nbits * 32:,.0f} GE")
    print()
    print("The paper quotes ~3500 GE for the PRNG of the first-order implementation.")
    print("That figure is for a smaller Trivium configuration and is sourced from")
    print("Cassiers et al., 'Randomness generation for secure hardware masking',")
    print("TCHES 2023 ([CMM+24]); re-run the flow with the matching NBITS/UNROLL")
    print("to reproduce the exact number.")
    print()
    print("Set --nbits/--report after re-running the flow for another configuration.")


if __name__ == "__main__":
    main()

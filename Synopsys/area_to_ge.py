#!/usr/bin/env python3
# Copyright (c) 2026 Niels Wieser, TU Darmstadt
# SPDX-License-Identifier: MIT
#
# Convert an area report produced by `report_area -hierarchy` to gate
# equivalents (GE).
#
#   python3 Synopsys/area_to_ge.py Synopsys/RPT/vivado_wrapper_mapped_area.rpt
#
# GE = area(um^2) / area(NAND2_X1).  The NAND2_X1 area is taken from the
# matching *_nand_area.rpt next to the report (the flow writes it there), or
# from --nand-area.  `report_area` itself always reports the library unit,
# which is um^2 for the Nangate 45 nm .db.

import argparse
import os
import sys

DEFAULT_ROWS = [
    ("vivado_wrapper", "total (full system)"),
    ("u_cpu", "CPU + bus (vivado_cpu, inside wrapper)"),
    ("u_cpu/u_top", "ibex_top"),
    ("u_cpu/u_top/gen_regfile_ff.register_file_i", "register file"),
    ("u_cpu/u_top/u_ibex_core/ex_block_i/alu_i", "ALU"),
    ("g_enc_ram.u_ram", "memory adapter (enc_memory)"),
    ("vivado_cpu", "total (CPU-only top)"),
    ("u_top", "ibex_top (CPU-only top)"),
    ("u_top/gen_regfile_ff.register_file_i", "register file (CPU-only top)"),
    ("u_top/u_ibex_core/ex_block_i/alu_i", "ALU (CPU-only top)"),
]


def read_nand(report, override):
    if override is not None:
        return override
    d = os.path.dirname(os.path.abspath(report))
    cand = os.path.join(d, os.path.basename(report).replace("_area.rpt", "_nand_area.rpt"))
    if os.path.exists(cand):
        vals = open(cand).read().split()
        if vals:
            return float(vals[0])
    return None


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("report")
    ap.add_argument("--nand-area", type=float, default=None)
    ap.add_argument("--row", action="append", default=None,
                    help="module path to include (may be repeated)")
    args = ap.parse_args()

    nand = read_nand(args.report, args.nand_area)
    if nand is None:
        sys.exit("NAND2_X1 area not found; pass --nand-area (e.g. 0.798)")

    rows = {name: label for name, label in DEFAULT_ROWS}
    if args.row:
        rows = {name: name for name in args.row}

    areas = {}
    for line in open(args.report):
        parts = line.split()
        if len(parts) < 2:
            continue
        name = parts[0]
        if name in rows:
            try:
                areas[name] = float(parts[1])
            except ValueError:
                pass

    print(f"NAND2_X1 = {nand} um^2  (GE = area / {nand})")
    print()
    print("| Block | Area (um^2) | GE |")
    print("| ----- | ----------- | -- |")
    for name, label in rows.items():
        if name in areas:
            a = areas[name]
            print(f"| {label} (`{name}`) | {a:.2f} | {a / nand:.1f} |")
    missing = [n for n in rows if n not in areas]
    if missing:
        print("\nNot found in report: " + ", ".join(missing), file=sys.stderr)


if __name__ == "__main__":
    main()

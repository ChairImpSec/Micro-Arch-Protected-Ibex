#!/usr/bin/env python3
# Copyright (c) 2026 Niels Wieser, TU Darmstadt
# SPDX-License-Identifier: MIT
#
# Reproduce Table 1 (area comparison) from the committed area reports.
#
#   python3 scripts/table1_area.py
#   python3 scripts/table1_area.py --markdown   # default
#   python3 scripts/table1_area.py --csv
#
# All values are `report_area` outputs in um^2 (Nangate 45nm fast corner).
# GE = um^2 / area(NAND2_X1); NAND2_X1 = 0.798 um^2 is read from the matching
# *_nand_area.rpt file. Table 1 of the paper is in um^2; see
# Synopsys/TABLE1_UNITS.md.

import argparse
import csv
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
NAND_DEFAULT = 0.798


def parse_area(path, wanted):
    """Return {name: absolute_area_um2} for wanted names in a report."""
    out = {}
    if not os.path.exists(path):
        return out
    for line in open(path, errors="ignore"):
        parts = line.split()
        if len(parts) < 2:
            continue
        name = parts[0]
        if name in wanted:
            try:
                out[name] = float(parts[1])
            except ValueError:
                pass
    return out


def nand_area(report):
    p = report.replace("_area.rpt", "_nand_area.rpt")
    if os.path.exists(p):
        vals = open(p).read().split()
        if vals:
            try:
                return float(vals[0])
            except ValueError:
                pass
    return NAND_DEFAULT


def row(label, total, alu, rf, adapter, nand):
    def ge(x):
        return None if x is None else x / nand

    return {
        "design": label,
        "total_um2": total,
        "total_ge": ge(total),
        "alu_um2": alu,
        "alu_ge": ge(alu),
        "rf_um2": rf,
        "rf_ge": ge(rf),
        "adapter_um2": adapter,
        "adapter_ge": ge(adapter),
    }


def fmt(x, digits=2):
    return "-" if x is None else f"{x:,.{digits}f}"


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--format", choices=["markdown", "csv"], default="markdown")
    ap.add_argument("--wrapper", default=os.path.join(ROOT, "Synopsys/RPT/vivado_wrapper_mapped_area.rpt"))
    ap.add_argument("--cpu", default=os.path.join(ROOT, "Synopsys/RPT/vivado_cpu_mapped_area.rpt"))
    ap.add_argument("--baseline", default=os.path.join(ROOT, "Baselines/coco/ibex_core_baseline_none_mapped_area.rpt"))
    ap.add_argument("--coco", default=os.path.join(ROOT, "Baselines/coco/ibex_core_coco_none_mapped_area.rpt"))
    ap.add_argument("--eliminate", default=os.path.join(ROOT, "Baselines/eliminate/ibex_top_mapped_area.rpt"))
    ap.add_argument("--nand", type=float, default=None)
    args = ap.parse_args()

    nand = args.nand if args.nand is not None else nand_area(args.wrapper)
    # Fall back to a report's own nand file if the wrapper report is absent.
    if not os.path.exists(args.wrapper):
        nand = args.nand if args.nand is not None else nand_area(args.baseline)

    rows = []

    if os.path.exists(args.wrapper):
        w = parse_area(args.wrapper, {
            "u_cpu",
            "u_cpu/u_top",
            "u_cpu/u_top/gen_regfile_ff.register_file_i",
            "u_cpu/u_top/u_ibex_core/ex_block_i/alu_i",
            "g_enc_ram.u_ram",
            "g_enc_ram.u_ram/g_prng.u_engine",
        })
        cpu = w.get("u_cpu")
        adapter = w.get("g_enc_ram.u_ram")
        total = None if cpu is None else cpu + (adapter or 0.0)
        rows.append(row("Ours (vivado_wrapper: u_cpu + adapter)", total,
                        w.get("u_cpu/u_top/u_ibex_core/ex_block_i/alu_i"),
                        w.get("u_cpu/u_top/gen_regfile_ff.register_file_i"),
                        adapter, nand))
    if os.path.exists(args.cpu):
        c = parse_area(args.cpu, {
            "vivado_cpu",
            "u_top",
            "u_top/gen_regfile_ff.register_file_i",
            "u_top/u_ibex_core/ex_block_i/alu_i",
        })
        rows.append(row("Ours (vivado_cpu, CPU only)", c.get("vivado_cpu"),
                        c.get("u_top/u_ibex_core/ex_block_i/alu_i"),
                        c.get("u_top/gen_regfile_ff.register_file_i"), None, nand))
    for label, path in [("Baseline Ibex", args.baseline), ("COCO", args.coco)]:
        d = parse_area(path, {"ibex_core", "register_file_i", "ex_block_i/alu_i"})
        if d:
            rows.append(row(label, d.get("ibex_core"), d.get("ex_block_i/alu_i"),
                            d.get("register_file_i"), None, nand))
    d = parse_area(args.eliminate, {
        "ibex_top",
        "gen_regfile_ff.register_file_i",
        "u_ibex_core/ex_block_i/alu_i",
        "u_ibex_core/load_store_unit_i/ibex_lsm_generator_i",
        "u_ibex_core/load_store_unit_i/ibex_lsm_generator_i/keccak_f100_2rounds_i",
    })
    if d:
        rows.append(row("eLIMInate", d.get("ibex_top"),
                        d.get("u_ibex_core/ex_block_i/alu_i"),
                        d.get("gen_regfile_ff.register_file_i"),
                        d.get("u_ibex_core/load_store_unit_i/ibex_lsm_generator_i"), nand))

    if args.format == "csv":
        w = csv.DictWriter(sys.stdout, fieldnames=list(rows[0].keys()))
        w.writeheader()
        for r in rows:
            w.writerow(r)
        return

    print(f"NAND2_X1 = {nand} um^2  (GE = um^2 / {nand})")
    print()
    print("| Design | Total (um²) | Total (GE) | ALU (um²) | ALU (GE) | RF (um²) | RF (GE) | Adapter (um²) | Adapter (GE) |")
    print("| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |")
    for r in rows:
        print("| {design} | {total_um2} | {total_ge} | {alu_um2} | {alu_ge} | {rf_um2} | {rf_ge} | {adapter_um2} | {adapter_ge} |".format(
            design=r["design"],
            **{k: fmt(v) for k, v in r.items() if k != "design"}))
    print()
    print("Note: `report_area` returns um^2. The paper's Table 1 absolute values are these")
    print("um^2 numbers (see Synopsys/TABLE1_UNITS.md); divide by {nand} for GE.".format(nand=nand))
    if rows and rows[0]["adapter_um2"] is not None:
        print()
        print("The committed wrapper uses the basic d+1-sharing adapter (mem_prng).")
        print(f"  adapter area: {fmt(rows[0]['adapter_um2'])} um^2; paper reports 1282 um^2.")
        print("  The paper's CPU total (32050 um^2) = CPU + 1282 um^2 adapter.")


if __name__ == "__main__":
    main()

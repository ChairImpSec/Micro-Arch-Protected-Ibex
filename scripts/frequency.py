#!/usr/bin/env python3
# Copyright (c) 2026 Niels Wieser, TU Darmstadt
# SPDX-License-Identifier: MIT
#
# Reproduce the timing/frequency claims of Section 5.2:
#   ours     285 MHz (3.50 ns)
#   baseline 400 MHz (2.50 ns)
#   eLIMInate 222 MHz (4.50 ns)
#
#   python3 scripts/frequency.py

import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def qor(path):
    if not os.path.exists(path):
        return None
    d = {}
    for line in open(path, errors="ignore"):
        if ":" not in line:
            continue
        k, v = line.split(":", 1)
        k = k.strip()
        try:
            d[k] = float(v.strip().split()[0])
        except (ValueError, IndexError):
            pass
    return d


def fmt_mhz(period_ns, slack_ns):
    target = 1000.0 / period_ns if period_ns else None
    achieved = None
    if period_ns is not None and slack_ns is not None:
        # A path closes at period - slack; positive slack means faster.
        p = period_ns - slack_ns
        achieved = 1000.0 / p if p > 0 else None
    return target, achieved


def main():
    ours_path = os.path.join(ROOT, "Synopsys/RPT/vivado_wrapper_mapped_qor.rpt")
    base_path = os.path.join(ROOT, "scripts/results/baseline_2500ps_qor.rpt")

    ours = qor(ours_path)
    if ours is None:
        sys.exit(f"Missing {ours_path}; run Synopsys/start_synthesis.sh first.")
    p = ours.get("Critical Path Clk Period")
    s = ours.get("Critical Path Slack")
    tgt, ach = fmt_mhz(p, s)
    print("Ours (vivado_wrapper, 3.50 ns target)")
    print(f"  clock period      : {p:.2f} ns")
    print(f"  worst slack (WNS) : {s:+.2f} ns")
    print(f"  target frequency  : {tgt:.1f} MHz   (paper: 285 MHz)")
    if ach:
        print(f"  achieved (WNS)    : {ach:.1f} MHz")
    print()

    base = qor(base_path)
    if base is not None:
        p = base.get("Critical Path Clk Period")
        s = base.get("Critical Path Slack")
        tgt, ach = fmt_mhz(p, s)
        print("Baseline Ibex (2.50 ns target)")
        print(f"  clock period      : {p:.2f} ns")
        print(f"  worst slack (WNS) : {s:+.2f} ns")
        print(f"  target frequency  : {tgt:.1f} MHz   (paper: 400 MHz)")
        if ach:
            print(f"  achieved (WNS)    : {ach:.1f} MHz")
    else:
        print(f"Baseline: no 2.5 ns report at {base_path}.")
        print("  Run: (cd scripts && dc_shell -64bit -f syn_baseline.tcl)")
        print("  (uses Baselines/coco/ibex_core_baseline_none_sv2v.v, Nangate 45nm)")
        print("  Paper: 400 MHz (2.50 ns).")
    print()


if __name__ == "__main__":
    main()

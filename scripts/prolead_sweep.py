#!/usr/bin/env python3
# Copyright (c) 2026 Niels Wieser, TU Darmstadt
# SPDX-License-Identifier: MIT
#
# Sweep PROLEAD over clock cycles for the compact firmware (Figure 7(d)).
#
# This needs the extended PROLEAD fork (generic memory cell) and a calibrated
# compact configuration. See Prolead/README.md. The script is a thin
# orchestration layer; adapt --cmd to the fork's CLI if needed.
#
#   python3 scripts/prolead_sweep.py --prolead /path/to/prolead \
#       --config Prolead/config_compact.json --cycles 0:2000 \
#       --output scripts/results/prolead_compact.csv
#
# Each run gets a temporary config with `clock_cycles` set to one cycle and
# `probe_placement` replaced by --probe. The report is scanned for the
# -log10(p) values (PROLEAD's default report format).

import argparse
import csv
import json
import os
import re
import subprocess
import sys
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PS = os.path.join(ROOT, "Prolead")


def parse_cycles(spec):
    if ":" in spec:
        a, b = spec.split(":", 1)
        return list(range(int(a), int(b) + 1))
    return [int(spec)]


def max_log10p(report, pattern):
    best = None
    if not os.path.exists(report):
        return None
    rx = re.compile(pattern)
    for line in open(report, errors="ignore"):
        for m in rx.finditer(line):
            try:
                v = float(m.group(1))
            except ValueError:
                continue
            best = v if best is None else max(best, v)
    return best


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--prolead", default=os.environ.get("PROLEAD", ""))
    ap.add_argument("--config", default=os.path.join(PS, "config_compact.json"))
    ap.add_argument("--cycles", default="0:0")
    ap.add_argument("--probe", default="(.*)")
    ap.add_argument("--output", default=os.path.join(ROOT, "scripts/results/prolead_compact.csv"))
    ap.add_argument("--pattern", default=r"(-?[0-9.]+)\s*$",
                    help="regex for the -log10(p) value at the end of a report line")
    ap.add_argument("--cmd", default=None,
                    help="command template, default: {prolead} -c {config} -r {report}")
    args = ap.parse_args()

    if not args.prolead or not os.path.exists(args.prolead):
        sys.exit("Set --prolead (or $PROLEAD) to the extended PROLEAD executable.")
    if not os.path.exists(args.config):
        sys.exit(f"Missing {args.config}. Start from Prolead/config_compact.template.json "
                 "and calibrate clock_cycles/probe_placement.")
    base = json.load(open(args.config))
    cmd_template = args.cmd or "{prolead} -c {config} -r {report}"

    os.makedirs(os.path.dirname(args.output), exist_ok=True)
    rows = []
    for cyc in parse_cycles(args.cycles):
        cfg = json.loads(json.dumps(base))
        cfg["side_channel_analysis"]["clock_cycles"] = [str(cyc)]
        cfg["side_channel_analysis"]["probe_placement"]["include"]["signals"] = args.probe
        with tempfile.TemporaryDirectory() as td:
            cfg_path = os.path.join(td, "config.json")
            report = os.path.join(td, "report.txt")
            json.dump(cfg, open(cfg_path, "w"), indent=2)
            cmd = cmd_template.format(prolead=args.prolead, config=cfg_path, report=report)
            print(f"[cycle {cyc}] {cmd}")
            rc = subprocess.call(cmd, shell=True)
            val = max_log10p(report, args.pattern) if rc == 0 else None
            rows.append({"cycle": cyc, "max_log10p": val, "rc": rc})
            print(f"  -> max -log10(p) = {val}")

    with open(args.output, "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=["cycle", "max_log10p", "rc"])
        w.writeheader()
        w.writerows(rows)
    print(f"Written {args.output}")


if __name__ == "__main__":
    main()

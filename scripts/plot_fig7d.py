#!/usr/bin/env python3
# Plot the PROLEAD sweep (Figure 7(d)-style: -log10(p) over the sweep).
import csv
import os
import sys

path = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(__file__), "results/prolead_compact.csv")
rows = [r for r in csv.DictReader(open(path)) if r.get("max_log10p") not in ("", "None")]
if not rows:
    sys.exit(f"No data in {path}")
try:
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt
except Exception as e:
    print(f"matplotlib unavailable ({e}); data is in {path}")
    sys.exit(0)
x = [int(r["cycle"]) for r in rows]
y = [float(r["max_log10p"]) for r in rows]
fig, ax = plt.subplots(figsize=(5, 3.2))
ax.plot(x, y, lw=1)
ax.set_xlabel("clock cycle")
ax.set_ylabel(r"$-\log_{10}(p)$")
ax.axhline(5, ls="--", c="0.5", lw=0.8)
ax.set_ylim(bottom=0)
fig.tight_layout()
out = os.path.splitext(path)[0] + ".pdf"
fig.savefig(out)
print(f"Wrote {out}")

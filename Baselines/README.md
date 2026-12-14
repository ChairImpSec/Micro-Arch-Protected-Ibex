# Baseline / comparison designs

The area numbers in Table 1 for the baseline Ibex, COCO and eLIMInate were
produced by us with the same Synopsys Design Compiler + Nangate 45 nm (fast
corner) flow as the protected core (`report_area`, unit **µm²**). This
directory contains the small `report_area` summaries (not the full RTL
checkouts, which are large).

| Directory | Design | Reports |
| --------- | ------ | ------- |
| `coco/` | Baseline Ibex and COCO-secured Ibex | `ibex_core_{baseline,coco}_none_mapped_{area,nand_area}.rpt` |
| `eliminate/` | eLIMInate (based on Ibex `05ef0e67`) | `ibex_top_mapped_{area,nand_area,qor,timing2}.rpt` (our Nangate synthesis; contains the ALU, RF and LSM adapter rows used in Table 1) |

`*/syn.tcl` are the Design Compiler scripts used for the runs (the paths inside
them are local paths and have to be adapted).

## Sources

* **COCO**: <https://github.com/isec-tugraz/coco-ibex.git>, commit
  `1ac262929d900d63d5ed702cd40edca1602a79c9`.
  The COCO paper's own Table 2 reports 20.2 kGE (base) and 22.1 kGE (secured)
  using Cadence Genus and the f130LL library; those are a different flow. The
  numbers in Table 1 are the Nangate re-synthesis from this directory.
* **eLIMInate**: <https://github.com/scarv/eliminate.git>, commit
  `35f19d0e13ee8bc016c6530ae54391b6fa7326e6`; the ISE/ASIC area result is from
  the eLIMInate design of [CPW24]. The eLIMInate paper itself only reports FPGA
  resource usage.

The full checkouts (`../COCO/`, `../ibex_eliminate/`) are kept out of the
artifact because of their size; the reports above are the exact results used
for Table 1.

## Important when re-running the synthesis

FuseSoC scans `--cores-root` recursively. Do **not** place a full Ibex checkout
(COCO, eLIMInate) inside this repository: its duplicate `lowrisc:ibex:ibex_top`
/ `ibex_core` cores shadow ours and `generate_rtl.sh` would synthesize the
wrong core. Keep the checkouts outside the repository (the small reports and
pre-generated baseline Verilog needed here are already in `Baselines/`).

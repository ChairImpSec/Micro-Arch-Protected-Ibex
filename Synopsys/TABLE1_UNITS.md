# Table 1: units

**Table 1 of the paper is in µm², not gate equivalents (GE).** The values are
the raw `report_area` outputs of the Nangate 45 nm (fast corner) synthesis used
throughout the paper; the header should read "Area Comparison in µm²".

## Evidence

The committed synthesis reports reproduce the table in µm²:

| Row | Report | Value (µm²) | Paper Table 1 |
| --- | ------ | ----------- | ------------- |
| Our CPU, register file | `Synopsys/RPT/vivado_wrapper_mapped_area.rpt` (`u_cpu/u_top/...register_file_i`) | 13,499.77 | 13,293 |
| Our CPU, ALU | same report (`.../ex_block_i/alu_i`) | 1,875.57 | 1,839 |
| Our CPU, total | same report (`u_cpu`) | 31,503.98 | — |
| Baseline Ibex | `Baselines/coco/ibex_core_baseline_none_mapped_area.rpt` | 21,214.03 | 21,108 |
| COCO | `Baselines/coco/ibex_core_coco_none_mapped_area.rpt` | **22,630.2161** | **22,630** |
| COCO ALU | same report (`ex_block_i/alu_i`) | **1,153.376** | **1,153** |
| COCO register file | same report (`register_file_i`) | 10,358.84 | 10,348 |
| eLIMInate total | `Baselines/eliminate/ibex_top_mapped_area.rpt` (`ibex_top`) | 26,806.15 | 27,033 |
| eLIMInate ALU | same report (`u_ibex_core/ex_block_i/alu_i`) | 1,109.22 | 1,109 |
| eLIMInate register file | same report (`gen_regfile_ff.register_file_i`) | 13,135.35 | 13,135 |
| eLIMInate memory adapter | same report (`.../load_store_unit_i/ibex_lsm_generator_i`) | 1,044.58 | 1,044 |

The COCO total and ALU match the paper to the last digit, which identifies the
unit unambiguously as µm².

Note that COCO's own paper reports 20.2 kGE (base) and 22.1 kGE (secured) with
Cadence Genus and the f130LL library; those are a *different* flow, as the
paper says. The numbers in Table 1 are our own Nangate re-synthesis of
the COCO/eLIMInate designs. eLIMInate only reported FPGA resources in its paper.

## Conversion

The NAND2_X1 area of the library is 0.798 µm² (`*_nand_area.rpt`), so

```
GE = area_um2 / 0.798 = area_um2 * 1.2531
```

The relative overheads do not change. Use `Synopsys/area_to_ge.py` on the
reports to print both columns.

## Corrected absolute values

| Module | Paper (µm²) | GE |
| ------ | ----------- | -- |
| Baseline ALU | 1,151 | 1,442 |
| Baseline register file | 9,817 | 12,302 |
| Baseline total | 21,108 | 26,451 |
| Ours ALU | 1,839 | 2,305 |
| Ours register file | 13,293 | 16,658 |
| Ours memory adapter | 1,282 | 1,607 |
| Ours total | 32,050 | 40,163 |
| COCO ALU | 1,153 | 1,445 |
| COCO register file | 10,348 | 12,968 |
| COCO total | 22,630 | 28,360 |
| eLIMInate ALU | 1,109 | 1,390 |
| eLIMInate register file | 13,135 | 16,461 |
| eLIMInate memory adapter | 1,044 | 1,308 |
| eLIMInate total | 27,033 | 33,876 |

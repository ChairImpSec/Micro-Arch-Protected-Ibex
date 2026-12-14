# PRNG / memory synthesis

This directory contains the RTL, synthesis scripts and result summaries behind
the PRNG and memory-area numbers in the paper:

* `HDL/RTL/` — `Trivium.sv`, `Trivium_PRNGs.sv` (unrolled Trivium PRNG),
  `FF_Memory.sv`, `FF_Memory_Generic.sv`, `CoCo_SecureMemory.sv`,
  `ram_1p.v`, `ram_1p_secure.v`.
* `SYN/BIN/syn.tcl` — the Design Compiler flow. The design is selected with
  `DESIGN` (lfsr, trivium, ff_mem, coco_mem, ff_mem_*, ram1p_*, coco_ram_*).
* `start_synthesis*.sh` — entry points; run them from this directory.
* `SYN/*_summary.txt` — the exact area summaries used in the paper
  (`coco_ram_batch_summary.txt`, `coco_ram_32k_64k_summary.txt`,
  `memory_batch_summary.txt`).
* `SYN/RPT/*_area.rpt`, `*_nand_area.rpt`, `*_qor.rpt` — the corresponding
  reports (the very large netlist/cell/report dumps are omitted).
* `OPENRAM/` — OpenRAM configuration scripts, `run_openram_batch.sh`, the
  macro summary and the small behavioural models. The generated GDS/LEF/SPICE
  macros are not included; `run_openram_batch.sh` regenerates them if OpenRAM
  is installed.

The Nangate fast corner is used from `../Synopsys/lib/nangate_45nm/` (or
`NANGATE_DIR`). Run from this directory:

```sh
./start_synthesis_trivium.sh        # Trivium_PRNGs
./start_synthesis_coco_ram_batch.sh # ram_1p / ram_1p_secure 1k/4k/16k
./start_synthesis_coco_ram_32k_64k.sh
( cd OPENRAM && ./run_openram_batch.sh )
```

Then `../scripts/table2_memory.sh` and `../scripts/prng_area.sh` read the
summaries/reports and print the paper's numbers.

## Credits

`ram_1p.v`, `ram_1p_secure.v`, `FF_Memory.sv` and `CoCo_SecureMemory.sv`
are derived from [coco-ibex](https://github.com/isec-tugraz/coco-ibex)
(Apache-2.0). The Trivium/LFSR RTL and the OpenRAM scripts are new
contributions (MIT). See the top-level `README.md` License table.

## Trivium reference

The unrolled Trivium implementation (`HDL/RTL/Trivium.sv`,
`HDL/RTL/Trivium_PRNGs.sv`) follows:

> G. Cassiers, L. Masure, C. Momin, T. Moos, A. Moradi, and F.-X. Standaert,
> "Randomness Generation for Secure Hardware Masking – Unrolled Trivium to the
> Rescue", IACR Communications in Cryptology, 1(2):4, 2024.
> <https://eprint.iacr.org/2023/1134>

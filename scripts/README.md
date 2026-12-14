# Reproduction scripts

One script per non-SCA result of the paper. By default the scripts use the
committed reports (seconds); pass `--run` to re-synthesize first (Design
Compiler + the bundled Nangate 45 nm fast corner).

| Paper result | Script | Source of the numbers |
| --- | --- | --- |
| **Table 1** — area comparison (ours, baseline, COCO, eLIMInate) | [`table1_area.sh`](table1_area.sh) / [`table1_area.py`](table1_area.py) | `Synopsys/RPT/`, `Baselines/coco/`, `Baselines/eliminate/` |
| **Table 2** — memory area in µm²/bit (1/4/16/32/64 kbit) | [`table2_memory.sh`](table2_memory.sh) / [`table2_memory.py`](table2_memory.py) | `PRNG-Synth/SYN/*summary*.txt`, `PRNG-Synth/OPENRAM/sram_batch_summary.txt` |
| **Figure 7(d)** — PROLEAD 1st-order on compact firmware | [`fig7d_prolead.sh`](fig7d_prolead.sh) + [`prolead_sweep.py`](prolead_sweep.py) + [`plot_fig7d.py`](plot_fig7d.py) | Needs the **PROLEAD fork** and a configured `Prolead/config_compact.json` |
| PROLEAD sanity check (library + config) | [`prolead_sanity.sh`](prolead_sanity.sh) | `Prolead/config_sanity.json` (AES config, 64 simulations), `Prolead/default_library.json`, `Synopsys/GATE/vivado_wrapper_mapped.v` |
| **§5.2 frequency** — 285 MHz ours / 400 MHz baseline | [`frequency.sh`](frequency.sh) / [`frequency.py`](frequency.py), [`syn_baseline.tcl`](syn_baseline.tcl) | `Synopsys/RPT/*_qor.rpt`, `scripts/results/baseline_2500ps_qor.rpt` |
| **§5.1 PRNG** — ≈3500 GE (Trivium) | [`prng_area.sh`](prng_area.sh) / [`prng_area.py`](prng_area.py) | `PRNG-Synth/SYN/RPT/Trivium_PRNGs_mapped_area.rpt`; paper figure from [CMM+24] |
| **§5.1 break-even** (9–12 kbit FF, 50–65 kbit SRAM) | — | derived from Table 2; see `PRNG-Synth/GE_RESULTS.md` |
| **§3 formal proofs** | — | pen-and-paper, no machine-checked artifact |
| **Figs. 7(a,b,c), 8** | — | SCA measurements (excluded) |

## Usage

```sh
./scripts/reproduce_all.sh            # all results from committed reports
./scripts/reproduce_all.sh --run      # re-run the syntheses (slow, needs DC)

./scripts/table1_area.sh              # Table 1 only
./scripts/table2_memory.sh            # Table 2 only
./scripts/prng_area.sh                # PRNG area
./scripts/frequency.sh                # timing/frequency
./scripts/prolead_sanity.sh           # PROLEAD library/config sanity (64 sims)
```

Outputs are written to `scripts/results/`.

### Table 1

`report_area` reports **µm²**; `GE = area / area(NAND2_X1)` with
`NAND2_X1 = 0.798 µm²`. Table 1 of the paper is in µm² — see
[`../Synopsys/TABLE1_UNITS.md`](../Synopsys/TABLE1_UNITS.md) for the comparison
with the COCO/eLIMInate reports and the GE-converted values.

The committed wrapper uses the basic d+1-sharing adapter (`mem_prng`,
922 µm² after removing the dead key/rounds MMIO block). The paper's Table 1
uses 1282 for that row; the script prints both and flags the difference.

### Table 2

The values come from the `PRNG-Synth` flow:
`start_synthesis_coco_ram_batch.sh` (1k/4k/16k), `start_synthesis_coco_ram_32k_64k.sh`
(32k/64k), and `OPENRAM/run_openram_batch.sh` (SRAM macros). The committed
summaries reproduce the paper's Table 2 exactly.

### Figure 7(d)

Needs the extended PROLEAD fork
([`ChairImpSec/PROLEAD@hw_sw_co_design`](https://github.com/ChairImpSec/PROLEAD/tree/hw_sw_co_design),
commit `ad81e6c`; see [`../Prolead/README.md`](../Prolead/README.md)) and a calibrated
`Prolead/config_compact.json` (start from `config_compact.template.json`).
Then:

```sh
PROLEAD=/path/to/prolead ./scripts/fig7d_prolead.sh --cycles 0:2000
```

The sweep regenerates the compact ROM `INIT` in `Prolead/default_library.json`
(and restores it afterwards), runs PROLEAD per cycle, and writes
`scripts/results/prolead_compact.csv` + `.pdf`.

Before a sweep, `scripts/prolead_sanity.sh` checks that the fork, the library
and the config work at all (64 simulations, paper cycle window/probes).

### Frequency

Ours is read from `Synopsys/RPT/vivado_wrapper_mapped_qor.rpt` (3.5 ns). The
baseline 400 MHz point is reproduced with `syn_baseline.tcl` from the
pre-generated `Baselines/coco/ibex_core_baseline_none_sv2v.v` at 2.5 ns.
`./scripts/frequency.sh --run` does both.

### PRNG

The provided `Trivium_PRNGs` RTL is synthesized with `PRNG-Synth/start_synthesis_trivium.sh`
(default `NBITS=1400, UNROLL=64`, 103,763 GE). The paper's ≈3500 GE figure is
for the first-order PRNG configuration. The unrolled Trivium construction
follows Cassiers et al.:

> G. Cassiers, L. Masure, C. Momin, T. Moos, A. Moradi, and F.-X. Standaert,
> "Randomness Generation for Secure Hardware Masking – Unrolled Trivium to the
> Rescue", IACR Communications in Cryptology, 1(2):4, 2024.
> <https://eprint.iacr.org/2023/1134>

`prng_area.py` prints both the measured area and that reference.

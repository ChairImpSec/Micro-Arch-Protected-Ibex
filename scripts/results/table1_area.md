NAND2_X1 = 0.798 um^2  (GE = um^2 / 0.798)

| Design | Total (um²) | Total (GE) | ALU (um²) | ALU (GE) | RF (um²) | RF (GE) | Adapter (um²) | Adapter (GE) |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Ours (vivado_wrapper: u_cpu + adapter) | 32,425.93 | 40,634.00 | 1,875.57 | 2,350.33 | 13,499.77 | 16,917.00 | 921.96 | 1,155.33 |
| Ours (vivado_cpu, CPU only) | 31,360.87 | 39,299.33 | 1,842.58 | 2,309.00 | 13,349.74 | 16,729.00 | - | - |
| Baseline Ibex | 21,214.03 | 26,584.00 | 1,118.00 | 1,401.00 | 10,077.94 | 12,629.00 | - | - |
| COCO | 22,630.22 | 28,358.67 | 1,153.38 | 1,445.33 | 10,358.84 | 12,981.00 | - | - |
| eLIMInate | 26,806.15 | 33,591.67 | 1,109.22 | 1,390.00 | 13,135.35 | 16,460.33 | 1,044.58 | 1,309.00 |

Note: `report_area` returns um^2. The paper's Table 1 absolute values are these
um^2 numbers (see Synopsys/TABLE1_UNITS.md); divide by 0.798 for GE.

The committed wrapper uses the basic d+1-sharing adapter (mem_prng).
  adapter area: 921.96 um^2; paper reports 1282 um^2.
  The paper's CPU total (32050 um^2) = CPU + 1282 um^2 adapter.

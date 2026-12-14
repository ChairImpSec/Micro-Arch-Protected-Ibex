Table 2: memory area in um^2/bit (Nangate 45nm / OpenRAM FreePDK45)

| Memory variant | Baseline (ram_1p) | COCO (ram_1p_secure) | SRAM (1RW macro) | COCO overhead | SRAM overhead |
| --- | ---: | ---: | ---: | ---: | ---: |
| 1 kbit | 8.007 | 8.816 | 8.834 | +10.1% | +10.3% |
| 4 kbit | 7.856 | 8.600 | 3.612 | +9.5% | -54.0% |
| 16 kbit | 7.808 | 8.532 | 1.757 | +9.3% | -77.5% |
| 32 kbit | 7.786 | 9.385 | 1.572 | +20.5% | -79.8% |
| 64 kbit | 7.784 | 9.348 | 1.425 | +20.1% | -81.7% |

Matches the values in the paper's Table 2 (baseline 8.01/7.86/7.81/7.79/7.78,
COCO 8.82/8.60/8.53/9.39/9.35, SRAM 8.83/3.61/1.76/1.57/1.43 um^2/bit).

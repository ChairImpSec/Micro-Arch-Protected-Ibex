# ---------------------------------------------------------------------------
# syn_cpu.tcl -- CPU-only top (CPU + bus, no ROM/RAM/framework registers)
#
# Top level:     vivado_cpu
# Cell flavour:  TARGET_ASIC, i.e. the same cell flavour as the CPU instance
#                inside vivado_wrapper. Use this run for the area/latency
#                comparison with other cores (Table 1 in the paper).
# Clock:         3.5 ns (285 MHz)
#
# Usage (from the repository root):
#     cd Synopsys && ./start_synthesis_cpu.sh
# ---------------------------------------------------------------------------

set VHDL_ENTITY vivado_cpu
set RTL_DEFINES {TARGET_ASIC=1}
set CLK_NAME    clk
set CLK_PERIOD  3.5
set CLK_WAVEFORM {0 1.75}
set WRITE_VHDL  0

source [file join [file dirname [file normalize [info script]]] syn_common.tcl]

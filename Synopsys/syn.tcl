# ---------------------------------------------------------------------------
# syn.tcl -- full evaluation system (CPU + ROM/RAM + framework MMIO)
#
# Top level:     vivado_wrapper
# Cell flavour:  TARGET_ASIC (Nangate 45 nm latch/AND gated clocks)
# Clock:         3.5 ns (285 MHz)
#
# Usage (from the repository root):
#     cd Synopsys && ./start_synthesis.sh
# or
#     cd Synopsys && dc_shell -64bit -f syn.tcl | tee RPT/dc_shell_wrapper.log
# ---------------------------------------------------------------------------

set VHDL_ENTITY vivado_wrapper
set RTL_DEFINES {TARGET_ASIC=1}
set CLK_NAME    clk
set CLK_PERIOD  3.5
set CLK_WAVEFORM {0 1.75}
set WRITE_VHDL  0

source [file join [file dirname [file normalize [info script]]] syn_common.tcl]

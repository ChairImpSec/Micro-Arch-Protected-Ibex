# Synthesize the unprotected Ibex baseline at 2.50 ns (400 MHz) with the
# bundled Nangate 45nm fast corner, for the frequency comparison (Section 5.2).
#
#   cd scripts && dc_shell -64bit -f syn_baseline.tcl
#
# The pre-generated SystemVerilog netlist is Baselines/coco/ibex_core_baseline_none_sv2v.v
# (coco-ibex, commit 1ac2629, RV32M none). Results:
#   scripts/results/baseline_2500ps_{area,qor,timing2,references}.rpt

set SCRIPT_DIR [file dirname [file normalize [info script]]]
set ROOT       [file normalize [file join $SCRIPT_DIR ..]]
set OUT_DIR    [file join $SCRIPT_DIR results]
file mkdir $OUT_DIR

# Nangate 45nm: NANGATE_DIR or the bundled fast corner.
if {[info exists ::env(NANGATE_DIR)] && $::env(NANGATE_DIR) ne ""} {
    set LIBDIR $::env(NANGATE_DIR)
} else {
    set LIBDIR [file join $ROOT Synopsys lib nangate_45nm]
}
set synthetic_library [list standard.sldb dw_foundation.sldb]
set std_cell_lib NANG45
set target_library [list [file join $LIBDIR NangateopenCellLibrary_fast.db]]
if {![file exists [lindex $target_library 0]]} {
    error "Missing [lindex $target_library 0]; set NANGATE_DIR"
}
set link_library [concat [list "*"] $target_library $synthetic_library]
set search_path [concat $search_path $LIBDIR]
define_design_lib WORK -path [file join $OUT_DIR WORK]
file mkdir [file join $OUT_DIR WORK]

set SRC [file join $ROOT Baselines coco ibex_core_baseline_none_sv2v.v]
if {![file exists $SRC]} { error "Missing $SRC" }

analyze -format sverilog $SRC
set hdlin_auto_declare false
set unresolved_reference z
elaborate ibex_core -lib WORK -update
if {[link] != 1} { error "link failed" }

set_dont_use [get_lib_cells NangateOpenCellLibrary/FA*]
set_dont_use [get_lib_cells NangateOpenCellLibrary/HA*]
set_dont_use [get_lib_cells NangateOpenCellLibrary/DFFRS_*]
set_dont_use [get_lib_cells NangateOpenCellLibrary/DFFSR_*]
set_dont_use [get_lib_cells NangateOpenCellLibrary/SDFF_*]
set_dont_use [get_lib_cells NangateOpenCellLibrary/AOI*]
set_dont_use [get_lib_cells NangateOpenCellLibrary/OAI*]
set_dont_use [get_lib_cells NangateOpenCellLibrary/CLKBUF*]

create_clock -name clk_i -period 2.5 -waveform {0 1.25} [get_ports clk_i]
set_max_area 0
set_resource_allocation area_only
set_resource_implementation area_only

compile -map_effort medium -area_effort medium
compile_ultra -no_autoungroup

report_qor   > [file join $OUT_DIR baseline_2500ps_qor.rpt]
report_area -nosplit -hierarchy > [file join $OUT_DIR baseline_2500ps_area.rpt]
report_timing -path end -significant_digits 2 -sort_by group \
    > [file join $OUT_DIR baseline_2500ps_timing2.rpt]
report_reference -nosplit > [file join $OUT_DIR baseline_2500ps_references.rpt]
puts "DONE: baseline 2.5 ns report in $OUT_DIR"
quit

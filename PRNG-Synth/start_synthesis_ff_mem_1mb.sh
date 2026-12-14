cp .synopsys_dc_ngate45.setup .synopsys_dc.setup

#rm -rf HDL/GATE/*
rm -rf SYN/DB/*
# rm -rf SYN/RPT/*
rm -rf SYN/SDC/*
rm -rf SYN/TIM/*
rm -rf SYN/WORK/*

# WARNING: 1 MB (262144 x 32) generic FF-based memory - 8,388,608 flip-flops
# plus a 262144:1 read mux per port. Expect this to take a very long time
# (likely many hours) or to fail outright on netlist size.
dc_shell -64bit -x "set DESIGN ff_mem_1mb" -f SYN/BIN/syn.tcl | tee SYN/dc_shell_script_ff_mem_1mb.log

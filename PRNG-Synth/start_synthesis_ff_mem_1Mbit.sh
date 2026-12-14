cp .synopsys_dc_ngate45.setup .synopsys_dc.setup

#rm -rf HDL/GATE/*
rm -rf SYN/DB/*
# rm -rf SYN/RPT/*
rm -rf SYN/SDC/*
rm -rf SYN/TIM/*
rm -rf SYN/WORK/*

# 1 Mbit (1,048,576 bits = 32768 x 32) generic FF-based memory - the
# largest FF data point we're actually targeting now, after ff_mem_1mb
# (8 Mbit / 1 MB) failed to finish in over a week.
dc_shell -64bit -x "set DESIGN ff_mem_1Mbit" -f SYN/BIN/syn.tcl | tee SYN/dc_shell_script_ff_mem_1Mbit.log

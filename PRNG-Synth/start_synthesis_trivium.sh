cp .synopsys_dc_ngate45.setup .synopsys_dc.setup

#rm -rf HDL/GATE/*
rm -rf SYN/DB/*
# rm -rf SYN/RPT/*
rm -rf SYN/SDC/*
rm -rf SYN/TIM/*
rm -rf SYN/WORK/*

dc_shell -64bit -x "set DESIGN trivium" -f SYN/BIN/syn.tcl | tee SYN/dc_shell_script_trivium.log

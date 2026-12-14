Section 3.1 (Double-Clocked Register):
Our register (and other cells) implementation can be found in: synthesis_system/rtl/DCR.v

Section 3.3 (General-Purpose Register File):
The GPR can be found in: rtl/ibex_register_file_ff.sv

Section 3.4 (Arithmetic and Logic Unit):
The ALU can be found in: rtl/ibex_alu.sv

Section 3.5 (Bus):
Out BUS implementation can be found in: shared/rtl/bus.sv

Section 3.6 (Memory):
The memory is split into multiple files:
The wrapper: synthesis_system/rtl/memory.sv
Encryption wrapper: synthesis_system/rtl/enc_memory.sv
PRNG Wrapper: synthesis_system/rtl/mem_prng.sv





Section 4 (Evaluation):
All firmware tests can be found in firmware/. 
aes: This test covers the firmware used for our AES testcases. The measurements of this firmware can be observed in Figure 8 in the paper.
compact: This test contains a smaller, more practical test firmware, which is designed to test for edge cases and helping us during development. Figure 7(a,b,c) in our paper contain plots for measurements on this firmware.
instr_test: This was not mentioned in the paper in contains the functional tests, comparing the results of our CPU with those produced by qemu. 
memory_test: The tests in this firmware, have been designed to test our memory implementation for leakage. It runs sequences, where we would expect to see leakage, should the implementation be insecure.


Section 5 (Comparison):
The area and performance for our implementation has been determined using the Synopsys reports. Here we have provided the Synopsys/RPT directory. The scripts can be found in Synopsys/syn.tcl (full system, vivado_wrapper) and Synopsys/syn_cpu.tcl (CPU-only, vivado_cpu); Synopsys/README.md documents the setup and both build commands. The baseline/COCO/eLIMInate area reports used for Table 1 are in Baselines/.

Note on units: report_area reports um^2. GE = area / area(NAND2_X1); the NAND2_X1 area used by the flow is written to the *_nand_area.rpt files (0.798 um^2 for Nangate 45). Table 1 in the paper is in um^2 (not GE); see Synopsys/TABLE1_UNITS.md for the evidence and the GE-converted values.

Section 4 (PROLEAD):
The PROLEAD library and AES configuration are in Prolead/. The extended PROLEAD itself is not included because of its size; see Prolead/README.md. Prolead/update_library.py regenerates the ROM INIT image from firmware/aes/firmware.mem.
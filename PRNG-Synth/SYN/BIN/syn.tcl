#
# Synopsys DC shell script for LFSR_PRNGs / Trivium_PRNGs / memory variants
# (see DESIGN below).
#
# possible synthesis Processes:
# AMI Semiconductor 0.35u CMOS (AMI350)
# UMC 0.18u CMOS (UMC180) (no logner supported by Europractice, use Faraday instead !!!)
# IHP 0.25u CMOS (IHP250)
# Faraday UMC 0.25u CMOS (FAR250)
# Faraday UMC 0.18u CMOS (FAR180)
# Faraday UMC 0.13u CMOS (FAR130)
#
# select the process by editing the hidden file "synopsys_dc.setup"
#
#-----------------------------------------------------------------------------
# It is assumed that a project directory structure has already been
# created using 'create_project' and that this synthesis script is
# executed from the project root directory $PROJECT_DIR
#-----------------------------------------------------------------------------

#-----------------------------------------------------------------------------
# Design related information (have to be adapted)
#-----------------------------------------------------------------------------

# Select which design to synthesize by setting DESIGN before sourcing this
# script, e.g.: dc_shell -64bit -x "set DESIGN trivium" -f SYN/BIN/syn.tcl
# Defaults to the LFSR bank if unset (see start_synthesis.sh / start_synthesis_trivium.sh)
    if { ![info exists DESIGN] } {
        set DESIGN "lfsr"
    }

# Set the top-level entity
    # ASIC target
    if { $DESIGN == "trivium" } {
        set VHDL_ENTITY Trivium_PRNGs
        # NBITS matches the LFSR bank's own comparison point (see
        # HDL/RTL/Trivium_PRNGs.sv header); UNROLL=64 is the fully
        # unrolled configuration ("unrolled Trivium")
        set TOP_PARAMETERS_LIST "NBITS=1400,UNROLL=64"
        set CLK_NAME clk
    } elseif { $DESIGN == "ff_mem" } {
        # Baseline "memory built from FFs" - Ibex's plain FF-based
        # register file (see HDL/RTL/FF_Memory.sv)
        set VHDL_ENTITY FF_Memory
        set TOP_PARAMETERS_LIST "RV32E=0,DataWidth=32"
        set CLK_NAME clk_i
    } elseif { $DESIGN == "coco_mem" } {
        # The "secure" register file coco-ibex actually ships (see
        # HDL/RTL/CoCo_SecureMemory.sv) - same storage as FF_Memory but
        # with the address-independent one-hot read/write countermeasure
        set VHDL_ENTITY CoCo_SecureMemory
        set TOP_PARAMETERS_LIST "RV32E=0,DataWidth=32"
        set CLK_NAME clk_i
    } elseif { $DESIGN == "ff_mem_1k" } {
        # Generic FF-based memory scaling point: 1024 bits (32 x 32),
        # same FF_Memory_Generic.sv used for the 4k/16k/1mb points below,
        # for a uniform-methodology scaling curve (as opposed to "ff_mem"
        # above, which is the Ibex-specific FF_Memory.sv used for the
        # CoCo comparison).
        set VHDL_ENTITY FF_Memory_Generic
        set TOP_PARAMETERS_LIST "WORDS=32,WIDTH=32"
        set CLK_NAME clk
        set TOP_LABEL FF_Memory_Generic_1k
    } elseif { $DESIGN == "ff_mem_4k" } {
        # 4096 bits (128 x 32) - matches the OpenRAM 4Kbit scaling point
        set VHDL_ENTITY FF_Memory_Generic
        set TOP_PARAMETERS_LIST "WORDS=128,WIDTH=32"
        set CLK_NAME clk
        set TOP_LABEL FF_Memory_Generic_4k
    } elseif { $DESIGN == "ff_mem_16k" } {
        # 16384 bits (512 x 32) - matches the OpenRAM 16Kbit scaling point
        set VHDL_ENTITY FF_Memory_Generic
        set TOP_PARAMETERS_LIST "WORDS=512,WIDTH=32"
        set CLK_NAME clk
        set TOP_LABEL FF_Memory_Generic_16k
    } elseif { $DESIGN == "ff_mem_1mb" } {
        # 1 MB (8,388,608 bits) generic FF-based memory, 1 RW port + 1 R
        # port - size- and port-matched against the OpenRAM SRAM macro at
        # the same size (see OPENRAM/sram_1rw1r_262144x32_config.py).
        # WARNING: this instantiates 8,388,608 flip-flops plus a
        # 262144:1 read mux per port - in practice this did not finish in
        # over a week of wall-clock time and was abandoned; use
        # ff_mem_1Mbit below instead unless you specifically need this
        # exact size and are prepared for a very long/possibly infeasible
        # run.
        set VHDL_ENTITY FF_Memory_Generic
        set TOP_PARAMETERS_LIST "WORDS=262144,WIDTH=32"
        set CLK_NAME clk
        set TOP_LABEL FF_Memory_Generic_1mb
    } elseif { $DESIGN == "ff_mem_1Mbit" } {
        # 1 Mbit (1,048,576 bits) generic FF-based memory, 1 RW port + 1 R
        # port - 8x smaller than ff_mem_1mb above (which did not finish in
        # over a week), chosen as a still-large but actually tractable
        # largest real FF data point. Not the same size as the OpenRAM 1MB
        # (8 Mbit) estimate - treat any comparison against that number as
        # an extrapolation, not a size-matched measurement.
        set VHDL_ENTITY FF_Memory_Generic
        set TOP_PARAMETERS_LIST "WORDS=32768,WIDTH=32"
        set CLK_NAME clk
        set TOP_LABEL FF_Memory_Generic_1Mbit
    } elseif { [regexp {^(coco_ram|ram1p)_(1k|4k|16k|32k|64k|1Mbit)$} $DESIGN -> RAM_KIND RAM_SIZE] } {
        # coco-ibex data memories (HDL/RTL/ram_1p_secure.v, HDL/RTL/ram_1p.v,
        # taken verbatim from isec-tugraz/coco-ibex shared/rtl/).
        #   coco_ram_<size>: ram_1p_secure - 2^b blocks of 2^a 32-bit words,
        #     one-hot addressing within a block (a LSBs), registered binary
        #     block select (b MSBs), i.e. the partially one-hot scheme of the
        #     CoCo paper (Sec. 4), built from FFs. a=3 (8-word blocks) is the
        #     coco-ibex default and kept fixed; b scales the size.
        #   ram1p_<size>: ram_1p - the plain single-port FF RAM coco-ibex
        #     ships, i.e. the port-matched (1RW, byte enables, registered
        #     read) unprotected baseline for ram_1p_secure.
        array set RAM_B     {1k 2  4k 4   16k 6   32k 7    64k 8    1Mbit 12}
        array set RAM_WORDS {1k 32 4k 128 16k 512 32k 1024 64k 2048 1Mbit 32768}
        if { $RAM_KIND == "coco_ram" } {
            set VHDL_ENTITY ram_1p_secure
            set TOP_PARAMETERS_LIST "a=3,b=$RAM_B($RAM_SIZE)"
            set TOP_LABEL CoCo_ram_1p_secure_${RAM_SIZE}
        } else {
            set VHDL_ENTITY ram_1p
            set TOP_PARAMETERS_LIST "Depth=$RAM_WORDS($RAM_SIZE)"
            set TOP_LABEL CoCo_ram_1p_${RAM_SIZE}
        }
        set CLK_NAME clk_i
    } else {
        set VHDL_ENTITY LFSR_PRNGs
        # size = output width in bits, start = starting index into the
        # LFSR_PRNG seed table
        set TOP_PARAMETERS_LIST "size=32,start=0"
        set CLK_NAME clk
    }

    # TOP_LABEL distinguishes report/output file names when several DESIGN
    # variants share the same VHDL_ENTITY (e.g. FF_Memory_Generic at
    # different sizes); defaults to VHDL_ENTITY when not set above.
    if { ![info exists TOP_LABEL] } {
        set TOP_LABEL $VHDL_ENTITY
    }

    set VHDL_ARCH 0

    #3.5 works
    set CLK_PERIOD 3.5
    set CLK_WAVEFORM {0 1.75}

    set_option -allow_unsupported_syntax false
    set_option -pedantic_mode true
    set_option -pedantic_errors true

#set n 4

# set VHDL_CONFIGURATION name 

#-----------------------------------------------------------------------------
# Flags that drive the script behavior (can be changed)
#
# RESOURCE_AREA (0 | 1)
# if 1, force the tool to share operators as much as possible
# COMPILE_SIMPLE (0 | 1)
# if 1, do a two-step compile without ungrouping
# if 0, do a two-step compilation with ungrouping in between
# OPT (string)
# can be used to have different mapped file names
# CLOCK_GATING (0 | 1)
# if 1, clock gating is enabled (requires a PowerCompiler licence)
# OPERAND_ISOLATION (0 | 1)
# if 1, operand isolation is enabled (requires a PowerCompiler licence)
#-----------------------------------------------------------------------------

    set RESOURCE_AREA 1
    set COMPILE_SIMPLE 1
    set CLOCK_GATING 0
    set OPERAND_ISOLATION 0

#-----------------------------------------------------------------------------
#----------------------- END OF USER CONFIGURATION ---------------------------
#-----------------------------------------------------------------------------


if {$CLK_NAME != "0"} {
	set OPT _${CLK_PERIOD}_ns ;  # to denote the clock period (e.g. 10us=100kHz)
} else {
	set OPT _no_clock
}

#-----------------------------------------------------------------------------
# Define synthesis environment
# PROCESS (AMI230 | IHP250 | UMC180 | FAR250 | FAR180 | FAR130)
#-----------------------------------------------------------------------------
  
set PROCESS $std_cell_lib
set OPT ${OPT}_$PROCESS

#-----------------------------------------------------------------------------
# Set File name extension
#-----------------------------------------------------------------------------

    if { $COMPILE_SIMPLE } {
           set OPT ${OPT}_simple 
    }

    if { $CLOCK_GATING } {
           set OPT ${OPT}_CG
    }

    if { $OPERAND_ISOLATION } {
          set OPT ${OPT}_OI
    }

#-----------------------------------------------------------------------------
# File names
#-----------------------------------------------------------------------------

    set suppress_errors [list CMD-041] ; # suppress information messages

    set SOURCE_FILE_NAME ${TOP_LABEL}
    set ROOT_FILE_NAME ${TOP_LABEL}
    set VHDL_SOURCE_FILE_NAME ${SOURCE_FILE_NAME}.vhd
    set ELAB_FILE_NAME ${ROOT_FILE_NAME}_elab
    set MAPPED_FILE_NAME ${ROOT_FILE_NAME}_mapped
    set DB_ELAB_FILE_NAME ${ELAB_FILE_NAME}.ddc
    set DB_MAPPED_FILE_NAME ${MAPPED_FILE_NAME}.ddc
    set VHDL_NETLIST_FILE_NAME ${MAPPED_FILE_NAME}.vhd
    set VLOG_NETLIST_FILE_NAME ${MAPPED_FILE_NAME}.v
    set SDF_FILE_NAME ${MAPPED_FILE_NAME}.sdf
    set SDC_FILE_NAME ${MAPPED_FILE_NAME}.sdc
    set RPT_AREA_FILE_NAME ${MAPPED_FILE_NAME}_area.rpt
    set RPT_TIMING_FILE_NAME ${MAPPED_FILE_NAME}_timing.rpt
    set RPT_RESOURCES_FILE_NAME ${MAPPED_FILE_NAME}_resources.rpt
    set RPT_REFERENCES_FILE_NAME ${MAPPED_FILE_NAME}_references.rpt
    set RPT_POWER_FILE_NAME ${MAPPED_FILE_NAME}_power.rpt
    set RPT_CELLS_FILE_NAME ${MAPPED_FILE_NAME}_cells.rpt
    set RPT_CLOCKGATING_FILE_NAME ${MAPPED_FILE_NAME}_clockgating.rpt
    set RPT_OPERANDISOLATION_FILE_NAME ${MAPPED_FILE_NAME}_operandisolation.rpt
    set RPT_FSM_FILE_NAME ${MAPPED_FILE_NAME}_fsm.rpt
    set RPT_CHK_FILE_NAME ${MAPPED_FILE_NAME}_check_design.rpt
    set RPT_CHK_TIMING_FILE_NAME ${MAPPED_FILE_NAME}_check_timing.rpt
    set RPT_UNGROUP_FILE_NAME ${MAPPED_FILE_NAME}_auto_ungroup.rpt
    set RPT_HIERARCHY_FILE_NAME ${MAPPED_FILE_NAME}_hierarchy.rpt
    set RPT_ALL_CONNECTED_FILE_NAME ${MAPPED_FILE_NAME}_all_connected.rpt
    set RPT_QOR_FILE_NAME ${MAPPED_FILE_NAME}_qor.rpt
    set RPT_NAND_AREA_FILE_NAME ${MAPPED_FILE_NAME}_nand_area.rpt

#-----------------------------------------------------------------------------
# Absolute paths
#-----------------------------------------------------------------------------
    set PROJECT_DIR [pwd]

    set VHDL_SOURCE_FILE ${PROJECT_DIR}/HDL/RTL/${VHDL_SOURCE_FILE_NAME}
    set VHDL_NETLIST_FILE ${PROJECT_DIR}/HDL/GATE/${VHDL_NETLIST_FILE_NAME}
    set VLOG_NETLIST_FILE ${PROJECT_DIR}/HDL/GATE/${VLOG_NETLIST_FILE_NAME}
    set DB_ELAB_FILE ${PROJECT_DIR}/SYN/DB/${DB_ELAB_FILE_NAME}
    set DB_MAPPED_FILE ${PROJECT_DIR}/SYN/DB/${DB_MAPPED_FILE_NAME}
    set SDF_FILE ${PROJECT_DIR}/SYN/TIM/${SDF_FILE_NAME}
    set SDC_FILE ${PROJECT_DIR}/SYN/SDC/${SDC_FILE_NAME}
    set RPT_AREA_FILE ${PROJECT_DIR}/SYN/RPT/${RPT_AREA_FILE_NAME}
    set RPT_TIMING_FILE ${PROJECT_DIR}/SYN/RPT/${RPT_TIMING_FILE_NAME}
    set RPT_RESOURCES_FILE ${PROJECT_DIR}/SYN/RPT/${RPT_RESOURCES_FILE_NAME}
    set RPT_REFERENCES_FILE ${PROJECT_DIR}/SYN/RPT/${RPT_REFERENCES_FILE_NAME}
    set RPT_POWER_FILE ${PROJECT_DIR}/SYN/RPT/${RPT_POWER_FILE_NAME}
    set RPT_CELLS_FILE ${PROJECT_DIR}/SYN/RPT/${RPT_CELLS_FILE_NAME}
    set RPT_CLOCKGATING_FILE ${PROJECT_DIR}/SYN/RPT/${RPT_CLOCKGATING_FILE_NAME}
    set RPT_OPERANDISOLATION_FILE ${PROJECT_DIR}/SYN/RPT/${RPT_OPERANDISOLATION_FILE_NAME}
    set RPT_FSM_FILE ${PROJECT_DIR}/SYN/RPT/${RPT_FSM_FILE_NAME}
    set RPT_CHK_FILE ${PROJECT_DIR}/SYN/RPT/${RPT_CHK_FILE_NAME}
    set RPT_CHK_TIMING_FILE ${PROJECT_DIR}/SYN/RPT/${RPT_CHK_TIMING_FILE_NAME}
    set RPT_UNGROUP_FILE ${PROJECT_DIR}/SYN/RPT/${RPT_UNGROUP_FILE_NAME}
    set RPT_HIERARCHY_FILE ${PROJECT_DIR}/SYN/RPT/${RPT_HIERARCHY_FILE_NAME}
    set RPT_ALL_CONNECTED_FILE ${PROJECT_DIR}/SYN/RPT/${RPT_ALL_CONNECTED_FILE_NAME}
    set RPT_QOR_FILE ${PROJECT_DIR}/SYN/RPT/${RPT_QOR_FILE_NAME}
    set RPT_NAND_AREA_FILE ${PROJECT_DIR}/SYN/RPT/${RPT_NAND_AREA_FILE_NAME}

#-----------------------------------------------------------------------------
# Analyze RTL source (need further customization)
#-----------------------------------------------------------------------------

    # SystemVerilog RTL sources for the PRNG design (VHDL analyze is broken
    # in this DC install, and the original LFSR VHDL relied on Xilinx-only
    # SRLC32E/SRLC16E primitives anyway, which have no ASIC standard-cell
    # equivalent; rewritten behaviorally in SV - see HDL/RTL/legacy_xilinx/
    # for the original Xilinx-targeted VHDL sources)
    # (order matters: leaf modules must be analyzed before the top level that instantiates them)
    if { $DESIGN == "trivium" } {
        set SV_SOURCES [list \
            ${PROJECT_DIR}/HDL/RTL/Trivium.sv \
            ${PROJECT_DIR}/HDL/RTL/Trivium_PRNGs.sv \
        ]
    } elseif { $DESIGN == "ff_mem" } {
        set SV_SOURCES [list \
            ${PROJECT_DIR}/HDL/RTL/FF_Memory.sv \
        ]
    } elseif { $DESIGN == "coco_mem" } {
        set SV_SOURCES [list \
            ${PROJECT_DIR}/HDL/RTL/CoCo_SecureMemory.sv \
        ]
    } elseif { $DESIGN == "ff_mem_1k" || $DESIGN == "ff_mem_4k" || $DESIGN == "ff_mem_16k" || $DESIGN == "ff_mem_1mb" || $DESIGN == "ff_mem_1Mbit" } {
        set SV_SOURCES [list \
            ${PROJECT_DIR}/HDL/RTL/FF_Memory_Generic.sv \
        ]
    } elseif { [info exists RAM_KIND] } {
        # coco-ibex RAMs are plain Verilog-2001; analyzed as sverilog (a
        # superset) like everything else in this flow
        set SV_SOURCES [list \
            ${PROJECT_DIR}/HDL/RTL/${VHDL_ENTITY}.v \
        ]
    } else {
        set SV_SOURCES [list \
            ${PROJECT_DIR}/HDL/RTL/LFSR_PRNG.sv \
            ${PROJECT_DIR}/HDL/RTL/LFSR_PRNGs.sv \
        ]
    }

    foreach src $SV_SOURCES {
        analyze -format sverilog -lib WORK $src
    }


#-----------------------------------------------------------------------------
# Elaborate design
#-----------------------------------------------------------------------------

    set hdlin_auto_declare false
    set unresolved_reference z

    # Parameters for the top level (set above: TOP_PARAMETERS_LIST)
    elaborate $VHDL_ENTITY -parameters $TOP_PARAMETERS_LIST -lib WORK -update

   set dc_shell_status [link]
   if {$dc_shell_status != 1} {
	echo " "
	echo "-----------------------------------------------------------"   
	echo "ERROR during eleborate. Design might have faults! "
	echo "Exit Script"
	echo "-----------------------------------------------------------"
	exit
   }

#-----------------------------------------------------------------------------
# Define operating conditions and wireload model
#-----------------------------------------------------------------------------
    
    if {$PROCESS == "UMC180"} {
           set OPERATING_COND nom_pvt   
           set_operating_conditions -library  umcl18g212t3_tc_180V_25C $OPERATING_COND
           set_wire_load_model -name suggested_10K -library umcl18g212t3_tc_180V_25C
	   # get AREA of 2-input NAND gate to calculate area in GE
	   set NAND_AREA [get_attribute {umcl18g212t3_tc_180V_25C/HDNAN2D1} area]

#do not use large flifpflops
#		set_dont_use [get_lib_cells umcl18g212t3_tc_180V_25C/HDD*]

#		set_prefer [get_lib_cells umcl18g212t3_tc_180V_25C/HDSDFPQ*]
#		set_prefer [get_lib_cells umcl18g212t3_tc_180V_25C/HDDFFPQ*]

   } elseif {$PROCESS == "UMC130"} {
	   # get AREA of 2-input NAND gate to calculate area in GE
	   set NAND_AREA [get_attribute {fsc0l_d_generic_core_ff1p32vm40c/ND2CLD} area]
   } elseif {$PROCESS == "UMC90"} {
	   # get AREA of 2-input NAND gate to calculate area in GE
	   set NAND_AREA [get_attribute {fsd0j_a_generic_core_ff1p32vm40c/ND2HLX1} area]
   } elseif {$PROCESS == "AMI350"} {
           set OPERATING_COND NOM
           set_operating_conditions -library MTC45000 $OPERATING_COND
           set_wire_load_model -name 1500to3000 -library MTC45000_WL_TYP 
	   # get AREA of 2-input NAND gate to calculate area in GE
	   set NAND_AREA [get_attribute {MTC45000/ND2} area]
   } elseif {$PROCESS == "IHP250"} {
	   # get AREA of 2-input NAND gate to calculate area in GE
	   set NAND_AREA [get_attribute {SESAME-LP2-IHP_0.25UM_tt_2.5_25/nd21d1} area]
   } elseif {$PROCESS == "FAR250"} {
	   # get AREA of 2-input NAND gate to calculate area in GE
	   set NAND_AREA [get_attribute {fs90a_c_sc_tc/ND2} area]
   } elseif {$PROCESS == "FAR180"} {
	   # get AREA of 2-input NAND gate to calculate area in GE
	   set NAND_AREA [get_attribute {fsa0a_c_sc_tc/ND2} area]
   } elseif {$PROCESS == "FAR130"} {
	   # get AREA of 2-input NAND gate to calculate area in GE
	   set NAND_AREA [get_attribute {fsc0h_d_sc_tc/ND2CHD} area]
   } elseif {$PROCESS == "IBM130"} {
	   # get AREA of 2-input NAND gate to calculate area in GE
	   set NAND_AREA [get_attribute {scx3_cmos8rf_lpvt_tt_1p2v_25c/NAND2XLTS} area]
   } elseif {$PROCESS == "NANG45"} {
	   # get AREA of 2-input NAND gate to calculate area in GE
	   set NAND_AREA [get_attribute {NangateOpenCellLibrary/NAND2_X1} area]

	   set_dont_use [get_lib_cells NangateOpenCellLibrary/FA*]
	   set_dont_use [get_lib_cells NangateOpenCellLibrary/HA*]

	#  set_dont_use [get_lib_cells NangateOpenCellLibrary/DFF_*]
	#  set_dont_use [get_lib_cells NangateOpenCellLibrary/DFFS_*]
    #  set_dont_use [get_lib_cells NangateOpenCellLibrary/DFFR_*]
	   set_dont_use [get_lib_cells NangateOpenCellLibrary/DFFRS_*]
	   set_dont_use [get_lib_cells NangateOpenCellLibrary/DFFSR_*]
	   set_dont_use [get_lib_cells NangateOpenCellLibrary/SDFF_*]
	   set_dont_use [get_lib_cells NangateOpenCellLibrary/SDFFR_*]
	   set_dont_use [get_lib_cells NangateOpenCellLibrary/SDFFS_*]
	   set_dont_use [get_lib_cells NangateOpenCellLibrary/SDFFRS_*]
	   set_dont_use [get_lib_cells NangateOpenCellLibrary/SDFFSR_*]

       set_dont_use [get_lib_cells NangateOpenCellLibrary/AOI*]
	   set_dont_use [get_lib_cells NangateOpenCellLibrary/OAI*]
	#  set_dont_use [get_lib_cells NangateOpenCellLibrary/MUX*]
	   
	   set_dont_use [get_lib_cells NangateOpenCellLibrary/CLKBUF*]
	#  set_dont_use [get_lib_cells NangateOpenCellLibrary/TBUF*]
	#  set_dont_use [get_lib_cells NangateOpenCellLibrary/INV*]


	#   set_dont_use [get_lib_cells NangateOpenCellLibrary/OR3*]
	#   set_dont_use [get_lib_cells NangateOpenCellLibrary/OR4*]
	#   set_dont_use [get_lib_cells NangateOpenCellLibrary/OR5*]
	   
	#   set_dont_use [get_lib_cells NangateOpenCellLibrary/NOR2*]
	#   set_dont_use [get_lib_cells NangateOpenCellLibrary/NOR3*]
	#   set_dont_use [get_lib_cells NangateOpenCellLibrary/NOR4*]
	#   set_dont_use [get_lib_cells NangateOpenCellLibrary/NOR5*]

	#   set_dont_use [get_lib_cells NangateOpenCellLibrary/XNOR2*]
	#   set_dont_use [get_lib_cells NangateOpenCellLibrary/XNOR3*]
	#   set_dont_use [get_lib_cells NangateOpenCellLibrary/XNOR4*]
	#   set_dont_use [get_lib_cells NangateOpenCellLibrary/XNOR5*]

	#   set_dont_use [get_lib_cells NangateOpenCellLibrary/XOR2*]
	#   set_dont_use [get_lib_cells NangateOpenCellLibrary/XOR3*]
	#   set_dont_use [get_lib_cells NangateOpenCellLibrary/XOR4*]
	#   set_dont_use [get_lib_cells NangateOpenCellLibrary/XOR5*]

	#   set_dont_use [get_lib_cells NangateOpenCellLibrary/AND3*]
	#   set_dont_use [get_lib_cells NangateOpenCellLibrary/AND4*]
	#   set_dont_use [get_lib_cells NangateOpenCellLibrary/AND5*]

	#   set_dont_use [get_lib_cells NangateOpenCellLibrary/NAND2*]
	#   set_dont_use [get_lib_cells NangateOpenCellLibrary/NAND3*]
	#   set_dont_use [get_lib_cells NangateOpenCellLibrary/NAND4*]
	#   set_dont_use [get_lib_cells NangateOpenCellLibrary/NAND5*]

	#   set_dont_use [get_lib_cells NangateOpenCellLibrary/BUF*]
   } else { }

#-----------------------------------------------------------------------------
# Define constraints
#-----------------------------------------------------------------------------
   if {$CLK_NAME != "0"} {
    create_clock -name $CLK_NAME -period $CLK_PERIOD -waveform $CLK_WAVEFORM [get_ports $CLK_NAME]
   }
   #set_input_delay $INPUT_DELAY -clock $CLK_NAME [list [all_inputs]]
   #set_output_delay $OUTPUT_DELAY -clock $CLK_NAME [list [all_outputs]]
   set_max_area 0

#-----------------------------------------------------------------------------
# Set resource allocation and implementation
#-----------------------------------------------------------------------------

    if { $RESOURCE_AREA } {
         set_resource_allocation area_only
         set_resource_implementation area_only
    }


#-----------------------------------------------------------------------------
# Enable Clock Gating
#-----------------------------------------------------------------------------
    
    if { $CLOCK_GATING } {
       #set_clock_gating_style
	insert_clock_gating
    }

#-----------------------------------------------------------------------------
# Allow operand isolation

#-----------------------------------------------------------------------------
# Allow operand isolation
#-----------------------------------------------------------------------------
    
    if { $OPERAND_ISOLATION } {
	set do_operand_isolation true       
	set_operand_isolation_style -logic adaptive -verbose
    }

#-----------------------------------------------------------------------------
# Save elaborated design and constraints
#-----------------------------------------------------------------------------

    write -hierarchy -format ddc -output $DB_ELAB_FILE


#-----------------------------------------------------------------------------
# Map design to gates
#-----------------------------------------------------------------------------
	#set set_dc_ultra_optimization true
	#set fsm_auto_inferring true
	#set fsm_enable_state_minimization true
    # set_dont_touch [get_designs {AND_gate OR_gate INV_gate DFF_cell}]
    # set_size_only [get_cells -hierarchical * -filter "ref_name == AND_gate"]
    # set_size_only [get_cells -hierarchical * -filter "ref_name == DFF_cell"]

    if { $COMPILE_SIMPLE } { 
	     # ungroup -all -flatten
         compile -map_effort medium -area_effort medium
         compile_ultra -no_autoungroup
    } else {
	  compile -map_effort medium -area_effort medium
	  ungroup -all -flatten
	  compile_ultra
    }

#-----------------------------------------------------------------------------
# Save mapped design
#-----------------------------------------------------------------------------

    write -hierarchy -format ddc -output $DB_MAPPED_FILE

#-----------------------------------------------------------------------------
# Check design
#-----------------------------------------------------------------------------
    check_design > $RPT_CHK_FILE
    all_connected * > $RPT_ALL_CONNECTED_FILE
    check_timing > $RPT_CHK_TIMING_FILE

#-----------------------------------------------------------------------------
# Generate reports
#-----------------------------------------------------------------------------

    set RPT_TIMING_FILE_NAME2 ${MAPPED_FILE_NAME}_timing2.rpt
    set RPT_TIMING_FILE2 ${PROJECT_DIR}/SYN/RPT/${RPT_TIMING_FILE_NAME2}

    report_timing -path end -significant_digits 2 -sort_by group > $RPT_TIMING_FILE2
    report_timing -path full -delay max -nworst 100 -max_paths 100 -significant_digits 2 -nosplit -sort_by group > $RPT_TIMING_FILE

    report_area -nosplit -hierarchy > $RPT_AREA_FILE
    report_resources -nosplit -hierarchy > $RPT_RESOURCES_FILE
    report_reference -nosplit > $RPT_REFERENCES_FILE
    report_cell -nosplit > $RPT_CELLS_FILE
    report_power -nosplit -hier -analysis_effort medium > $RPT_POWER_FILE
    report_clock_gating -gating_elements -gated -nosplit -ungated -style > $RPT_CLOCKGATING_FILE
    report_operand_isolation -all_objects -verbose  > $RPT_OPERANDISOLATION_FILE
    report_fsm > $RPT_FSM_FILE
    report_auto_ungroup > $RPT_UNGROUP_FILE
    report_hierarchy -full > $RPT_HIERARCHY_FILE
    report_qor > $RPT_QOR_FILE
    echo $NAND_AREA > $RPT_NAND_AREA_FILE

#-----------------------------------------------------------------------------
# Generate VHDL netlist
#-----------------------------------------------------------------------------

    change_names -rule vhdl -hierarchy -verbose
    write -format vhdl -hierarchy -output $VHDL_NETLIST_FILE
    write_file -format ddc -output synopsys.ddc
#-----------------------------------------------------------------------------
# Generate SDF data
#-----------------------------------------------------------------------------

    write_sdf -version 2.1 $SDF_FILE

#-----------------------------------------------------------------------------
# Generate Verilog netlist
#
# The design is reloaded from scratch to avoid potential naming problems
# when using the netlist for placement and routing
#-----------------------------------------------------------------------------

    remove_design -all
    read_file -format ddc $DB_MAPPED_FILE
    change_names -rule verilog -hierarchy -verbose
    write -format verilog -hierarchy -output $VLOG_NETLIST_FILE

#-----------------------------------------------------------------------------

#-----------------------------------------------------------------------------
# End Design Compiler
#-----------------------------------------------------------------------------



    remove_design -all

  quit

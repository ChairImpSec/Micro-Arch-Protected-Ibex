// Baseline "memory built from FFs" comparison point: the plain flip-flop
// based RISC-V register file, as used by upstream Ibex
// (https://github.com/lowRISC/ibex, rtl/ibex_register_file_ff.sv) and by
// coco-ibex (https://github.com/isec-tugraz/coco-ibex) when its
// REGREAD_SECURE/REGWRITE_SECURE defines (rtl/secure.sv) are OFF -
// i.e. exactly what CoCo_SecureMemory.sv below is measured against.
//
// 32 x 32-bit register file (RV32E=0, DataWidth=32), register 0 hardwired
// to zero, two read ports addressed combinationally by a 5-bit binary
// address (raddr_a_i/raddr_b_i) - the address decode CoCo_SecureMemory.sv
// avoids for side-channel reasons.
module FF_Memory #(
    parameter bit          RV32E     = 1'b0,
    parameter int unsigned DataWidth = 32
) (
    input  logic                 clk_i,
    input  logic                 rst_ni,
    input  logic                 test_en_i,  // unused here, kept for interface parity with the latch-based variant

    input  logic [4:0]           raddr_a_i,
    output logic [DataWidth-1:0] rdata_a_o,

    input  logic [4:0]           raddr_b_i,
    output logic [DataWidth-1:0] rdata_b_o,

    input  logic [4:0]           waddr_a_i,
    input  logic [DataWidth-1:0] wdata_a_i,
    input  logic                 we_a_i
);

    localparam int unsigned ADDR_WIDTH = RV32E ? 4 : 5;
    localparam int unsigned NUM_WORDS  = 2 ** ADDR_WIDTH;

    logic [NUM_WORDS-1:0][DataWidth-1:0] rf_reg;
    logic [NUM_WORDS-1:1][DataWidth-1:0] rf_reg_tmp;
    logic [NUM_WORDS-1:1]                we_a_dec;

    always_comb begin : we_a_decoder
        for (int unsigned i = 1; i < NUM_WORDS; i++) begin
            we_a_dec[i] = (waddr_a_i == 5'(i)) ? we_a_i : 1'b0;
        end
    end

    // loop from 1 to NUM_WORDS-1 as R0 is nil
    always_ff @(posedge clk_i or negedge rst_ni) begin
        if (!rst_ni) begin
            rf_reg_tmp <= '{default: '0};
        end else begin
            for (int r = 1; r < NUM_WORDS; r++) begin
                if (we_a_dec[r]) rf_reg_tmp[r] <= wdata_a_i;
            end
        end
    end

    // R0 is nil
    assign rf_reg[0]              = '0;
    assign rf_reg[NUM_WORDS-1:1]  = rf_reg_tmp[NUM_WORDS-1:1];

    assign rdata_a_o = rf_reg[raddr_a_i];
    assign rdata_b_o = rf_reg[raddr_b_i];

endmodule

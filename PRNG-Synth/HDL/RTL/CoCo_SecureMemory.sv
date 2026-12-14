// The "secure" register file used by coco-ibex
// (https://github.com/isec-tugraz/coco-ibex, rtl/ibex_register_file_ff.sv
// with REGREAD_SECURE and REGWRITE_SECURE, both unconditionally defined in
// rtl/secure.sv, so this is coco-ibex's only shipped register-file mode).
//
// Structurally identical storage to FF_Memory.sv (32 x 32-bit, R0 tied to
// zero), but the side-channel countermeasure removes the combinational
// address decoder from the read path entirely: instead of the CPU
// supplying a binary raddr and the regfile muxing it out, the CPU must
// supply a fully one-hot read_enable vector (one bit per register) and
// every read is an OR-of-AND across ALL registers/bits regardless of
// which one is actually being read - so read cost/switching activity is
// address-independent. The write path similarly requires a one-hot
// write_enable_secure_i per-register line, ANDed bitwise into the write
// data, in addition to the still-address-decoded we_a_dec.
//
// This is the "fixed secure implementation" comparison point against
// FF_Memory.sv (baseline) and an adapter-based approach that could swap
// in a cheaper backing memory instead of paying this fixed cost always.
module CoCo_SecureMemory #(
    parameter bit          RV32E     = 1'b0,
    parameter int unsigned DataWidth = 32
) (
    input  logic                 clk_i,
    input  logic                 rst_ni,
    input  logic                 test_en_i,  // unused here, kept for interface parity with the latch-based variant

    input  logic [31:0]          read_enable_a_i,
    output logic [DataWidth-1:0] rdata_a_o,

    input  logic [31:0]          read_enable_b_i,
    output logic [DataWidth-1:0] rdata_b_o,

    input  logic [31:0]          write_enable_secure_i,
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

    always_ff @(posedge clk_i or negedge rst_ni) begin
        if (!rst_ni) begin
            rf_reg_tmp <= '{default: '0};
        end else begin
            for (int reg_id = 1; reg_id < NUM_WORDS; reg_id++) begin
                for (int bit_id = 0; bit_id < DataWidth; bit_id++) begin
                    if (we_a_dec[reg_id]) begin
                        rf_reg_tmp[reg_id][bit_id] <= (wdata_a_i[bit_id] & write_enable_secure_i[reg_id]);
                    end
                end
            end
        end
    end

    // R0 is nil
    assign rf_reg[0]             = '0;
    assign rf_reg[NUM_WORDS-1:1] = rf_reg_tmp[NUM_WORDS-1:1];

    always_comb begin : reg_read_with_read_enable
        rdata_a_o = '0;
        rdata_b_o = '0;
        for (int reg_id = 0; reg_id < NUM_WORDS; reg_id++) begin
            for (int bit_id = 0; bit_id < DataWidth; bit_id++) begin
                rdata_a_o[bit_id] = rdata_a_o[bit_id] | (rf_reg[reg_id][bit_id] & read_enable_a_i[reg_id]);
                rdata_b_o[bit_id] = rdata_b_o[bit_id] | (rf_reg[reg_id][bit_id] & read_enable_b_i[reg_id]);
            end
        end
    end

endmodule

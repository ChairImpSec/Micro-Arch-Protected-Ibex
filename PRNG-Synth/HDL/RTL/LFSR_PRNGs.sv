// Behavioral, ASIC-synthesizable replacement for the original Xilinx
// SRLC32E/SRLC16E-based implementation (see HDL/RTL/legacy_xilinx/).
//
// Instantiates `size` LFSR_PRNG lanes, seeded with consecutive SELCONFIG
// values starting at `start`, exactly as the original generate loop did.
module LFSR_PRNGs #(
    parameter int size,
    parameter int start
) (
    input  logic clk,
    input  logic rst,
    input  logic en,
    output logic [size-1:0] output_bus
);

    genvar i;
    generate
        for (i = 0; i < size; i++) begin : lfsrs
            LFSR_PRNG #(
                .SELCONFIG(i + start)
            ) lfsr_inst (
                .clk(clk),
                .rst(rst),
                .en(en),
                .output_bit(output_bus[i])
            );
        end
    endgenerate

endmodule

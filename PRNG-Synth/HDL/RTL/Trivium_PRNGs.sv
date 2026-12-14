// Construction follows G. Cassiers, L. Masure, C. Momin, T. Moos, A. Moradi,
// and F.-X. Standaert, "Randomness Generation for Secure Hardware Masking -
// Unrolled Trivium to the Rescue", IACR Communications in Cryptology,
// 1(2):4, 2024. https://eprint.iacr.org/2023/1134
//
// The original VHDL tabulated only 4 fixed (KEY,IV) pairs and asserted
// NINST <= 4, since it was only ever meant to cover the 178-bit case (3
// instances). For an arbitrary NBITS (e.g. NBITS=1400 -> NINST=22), we
// instead derive a distinct pair per instance as KEY_BASE/IV_BASE XORed
// with the instance index - instance 0 reproduces the original tabulated
// KEYS[0]/IVS[0] exactly, and every subsequent instance differs from it
// (distinctness of the tuple only needs KEY to differ, which XORing with
// a unique index guarantees). Per the original header, these only need to
// be unpredictable in sequence structure, not secret.
module Trivium_PRNGs #(
    parameter int NBITS  = 178,
    parameter int UNROLL = 64
) (
    input  logic clk,
    input  logic rst,
    input  logic en,
    output logic [NBITS-1:0] output_bus,
    output logic ready
);

    // ceil(NBITS / UNROLL)
    localparam int NINST = (NBITS + UNROLL - 1) / UNROLL;

    localparam logic [79:0] KEY_BASE = 80'h0053a6f94c9ff24598eb;
    localparam logic [79:0] IV_BASE  = 80'h0d74db42a91077de1234;

    logic [NINST*UNROLL-1:0] wide;
    logic [NINST-1:0] rdy;

    genvar i;
    generate
        for (i = 0; i < NINST; i++) begin : gen
            Trivium #(
                .KEY(KEY_BASE ^ 80'(i)),
                .IV(IV_BASE ^ 80'(i)),
                .UNROLL(UNROLL)
            ) inst (
                .clk(clk),
                .rst(rst),
                .en(en),
                .dout(wide[(i+1)*UNROLL-1 -: UNROLL]),
                .ready(rdy[i])
            );
        end
    endgenerate

    // All instances share clk/rst/en and therefore warm up in lockstep;
    // instance 0 speaks for the bank.
    assign ready      = rdy[0];
    assign output_bus = wide[NBITS-1:0];

endmodule

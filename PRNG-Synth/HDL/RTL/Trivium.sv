// The unrolled construction follows G. Cassiers, L. Masure, C. Momin, T. Moos,
// A. Moradi, and F.-X. Standaert, "Randomness Generation for Secure Hardware
// Masking - Unrolled Trivium to the Rescue", IACR Communications in
// Cryptology, 1(2):4, 2024. https://eprint.iacr.org/2023/1134
//
// Trivium (de Canniere & Preneel, eSTREAM hardware portfolio), unrolled by
// UNROLL steps per clock, used here as a nonlinear-state comparison point
// against the LFSR bank: unlike LFSR_PRNGs (one shared 64-bit-window linear
// polynomial per instance, phase-shifted only), Trivium's 288-bit state
// with AND terms in the feedback gives keystream bits that are not linear
// functions of a short shared window, and differently-keyed instances are
// not phase shifts of one another.
//
// UNROLLING: the nearest tap to a freshly inserted bit sits 66 positions
// away (s66), so up to 64 update steps can be evaluated from one state
// snapshot without reading a position written earlier in the same batch
// (see the original VHDL header for the exact tap-distance argument).
//
// WARM-UP: the cipher discards 4*288 = 1152 update steps after loading key
// and IV. UNROLL must divide 1152 so the discard boundary lands on a clock
// edge; ready rises on that same edge.
//
// BIT ORDER: dout[UNROLL-1] is the FIRST keystream bit of this cycle's
// batch, descending to dout[0] as the last.
module Trivium #(
    parameter logic [79:0] KEY    = 80'h0053a6f94c9ff24598eb,
    parameter logic [79:0] IV     = 80'h0d74db42a91077de1234,
    parameter int          UNROLL = 64
) (
    input  logic clk,
    input  logic rst,
    input  logic en,
    output logic [UNROLL-1:0] dout,
    output logic ready
);

    localparam int WARM_STEPS  = 4 * 288;
    localparam int WARM_CYCLES = WARM_STEPS / UNROLL;

    // s[i-1] holds s_i of the spec (1-indexed s1..s288); every tap below
    // can then be read straight off the paper with a plain "-1".
    logic [287:0] s;
    logic [UNROLL-1:0] dout_reg;
    int unsigned warm_cnt;
    logic ready_r;

    function automatic logic [287:0] init_state();
        logic [287:0] v;
        v = '0;
        for (int i = 1; i <= 80; i++) begin
            v[i-1]    = KEY[80-i];   // s_i      = K_i   (K1 = KEY[79])
            v[92+i]   = IV[80-i];    // s_{93+i} = IV_i
        end
        v[285] = 1'b1; // s286
        v[286] = 1'b1; // s287
        v[287] = 1'b1; // s288
        return v;
    endfunction

    always_ff @(posedge clk) begin
        if (rst) begin
            s        <= init_state();
            dout_reg <= '0;
            warm_cnt <= 0;
            ready_r  <= 1'b0;
        end else if (en) begin
            logic [287:0] v;
            logic t1, t2, t3;
            logic [UNROLL-1:0] z;
            v = s;
            for (int i = 0; i < UNROLL; i++) begin
                t1 = v[65]  ^ v[92];
                t2 = v[161] ^ v[176];
                t3 = v[242] ^ v[287];
                z[UNROLL-1-i] = t1 ^ t2 ^ t3;
                t1 = t1 ^ (v[90]  & v[91])  ^ v[170];
                t2 = t2 ^ (v[174] & v[175]) ^ v[263];
                t3 = t3 ^ (v[285] & v[286]) ^ v[68];
                v = {v[286:177], t2, v[175:93], t1, v[91:0], t3};
            end
            s        <= v;
            dout_reg <= z;

            // warm_cnt saturates at WARM_CYCLES; the edge on which it is
            // already saturated is the edge that clocks in the first
            // post-warm-up word, so ready rises with it.
            if (warm_cnt != WARM_CYCLES) begin
                warm_cnt <= warm_cnt + 1;
            end else begin
                ready_r <= 1'b1;
            end
        end
    end

    assign dout  = dout_reg;
    assign ready = ready_r;

endmodule

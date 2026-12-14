// Generic FF-based memory for large-scale comparison against the
// OpenRAM-generated SRAM macros (see OPENRAM/). Unlike FF_Memory.sv (which
// mirrors Ibex's specific register file: R0 hardwired to zero, 2
// independent read ports), this is a plain WORDS x WIDTH flip-flop array
// with the same 1 RW port + 1 R port structure used for the OpenRAM SRAM
// macros, so the two are a direct, size-matched, port-matched comparison.
//
// Both ports read combinationally (address -> WORDS:1 mux), matching how
// FF_Memory.sv/CoCo_SecureMemory.sv read - i.e. this is exactly what you
// get synthesizing a behavioral memory array with a standard-cell-only
// flow, no memory compiler involved.
module FF_Memory_Generic #(
    parameter int WORDS = 262144,
    parameter int WIDTH = 32
) (
    input  logic                       clk,

    // Read/write port
    input  logic [$clog2(WORDS)-1:0]   rw_addr,
    input  logic [WIDTH-1:0]           rw_wdata,
    input  logic                       rw_we,
    output logic [WIDTH-1:0]           rw_rdata,

    // Read-only port
    input  logic [$clog2(WORDS)-1:0]   r_addr,
    output logic [WIDTH-1:0]           r_rdata
);

    logic [WIDTH-1:0] mem [WORDS-1:0];

    always_ff @(posedge clk) begin
        if (rw_we) begin
            mem[rw_addr] <= rw_wdata;
        end
    end

    assign rw_rdata = mem[rw_addr];
    assign r_rdata  = mem[r_addr];

endmodule

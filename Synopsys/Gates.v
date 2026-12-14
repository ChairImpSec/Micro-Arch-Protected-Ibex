`timescale 1ns / 1ps

//
// -----------------------------------------------------------------
// COMPANY : Ruhr University Bochum
// AUTHOR  : Amir Moradi (amir.moradi@rub.de)
// DOCUMENT: https://eprint.iacr.org/2021/569/
// -----------------------------------------------------------------
//
// Copyright (c) 2021, David Knichel, Amir Moradi, Nicolai Müller, Pascal Sasdrich
//
// All rights reserved.
//
// THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS" AND
// ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED
// WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE
// DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDER OR CONTRIBUTERS BE LIABLE FOR ANY
// DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES
// (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES;
// LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND
// ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT
// (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF THIS
// SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
//
// Please see LICENSE and README for license and further instructions.
//


//////////////////////////////////////////////////////////////////////////////////

module AND(
    input  A,
	 input  B,
    output Y
    );

 assign Y = A & B;

endmodule

//////////////////////////////////////////////////////////////////////////////////

module NAND(
    input  A,
	 input  B,
    output Y
    );

 assign Y = ~(A & B);

endmodule

//////////////////////////////////////////////////////////////////////////////////

module OR(
    input  A,
	 input  B,
    output Y
    );

 assign Y = A | B;

endmodule

//////////////////////////////////////////////////////////////////////////////////

module NOR(
    input  A,
	 input  B,
    output Y
    );

 assign Y = ~(A | B);

endmodule

//////////////////////////////////////////////////////////////////////////////////

module XOR(
    input  A,
	 input  B,
    output Y
    );

 assign Y = A ^ B;

endmodule

module XOR_gate #(
  parameter N = 1
)(
  input  wire [N-1:0] A, 
  input  wire [N-1:0] B,
  output wire [N-1:0] Z
);
  generate
    genvar i;
    for (i = 0; i < N; i = i + 1) begin: fanout
      XOR2_X1 nang45_or (.A(A[i]), .B(B[i]), .Z(Z[i]));
    end
  endgenerate
endmodule

//////////////////////////////////////////////////////////////////////////////////

module XNOR(
    input  A,
	 input  B,
    output Y
    );

 assign Y = ~(A ^ B);

endmodule

//////////////////////////////////////////////////////////////////////////////////

module NOT(
    input  A,
    output Y
    );

 assign Y = ~A;

endmodule

//////////////////////////////////////////////////////////////////////////////////

module BUFF(
    input  A,
    output Y
    );

 assign Y = A;

endmodule

module BUF_X2(
    input  A,
    output Z
    );

 assign Z = A;

endmodule

module BUF_X3(
    input  A,
    output Z
    );

 assign Z = A;

endmodule

module BUF_X4(
    input  A,
    output Z
    );

 assign Z = A;

endmodule

module BUF_X8(
    input  A,
    output Z
    );

 assign Z = A;

endmodule

module BUF_X16(
    input  A,
    output Z
    );

 assign Z = A;

endmodule

module BUF_X32(
    input  A,
    output Z
    );

 assign Z = A;

endmodule

//////////////////////////////////////////////////////////////////////////////////

module DFF(
    input  C,
	 input  D,
    output reg Q = 1'b0
    );

	always @(posedge C) 
	begin
		Q <= D; 
	end 
	
endmodule

//////////////////////////////////////////////////////////////////////////////////

module DFF_X(
    input  C,
	 input  D,
    output reg Q = 1'b0,
    output QN
    );

	always @(posedge C) 
	begin
		Q <= D; 
	end 

	assign QN = ~Q;
	
endmodule

//////////////////////////////////////////////////////////////////////////////////

module DFFS_X1(
    input  D,
	input  CK,
	input  SN,
    output reg Q = 1'b0,
    output QN
    );

	always @(posedge CK) 
	begin
		Q <= ~SN | D; 
	end 

	assign QN = ~Q;
	
endmodule


module DFFS_X2(
    input  D,
	input  CK,
	input  SN,
    output reg Q = 1'b0,
    output QN
    );

	always @(posedge CK) 
	begin
		Q <= ~SN | D; 
	end 

	assign QN = ~Q;
	
endmodule

//////////////////////////////////////////////////////////////////////////////////

module DFFR_X1(
    input  D,
	input  CK,
	input  RN,
    output reg Q = 1'b0,
    output QN
    );

	always @(posedge CK) 
	begin
		Q <= RN & D; 
	end 

	assign QN = ~Q;
	
endmodule

//////////////////////////////////////////////////////////////////////////////////

module DFFR_X2(
    input  D,
	input  CK,
	input  RN,
    output reg Q = 1'b0,
    output QN
    );

	always @(posedge CK) 
	begin
		Q <= RN & D; 
	end 

	assign QN = ~Q;
	
endmodule

//////////////////////////////////////////////////////////////////////////////////

module DLL_X1(
    input  D,
	input  GN,
    output reg Q = 1'b0,
    output QN
    );

	always @(~GN) 
	begin
		if (~GN)
			Q <= D; 
	end
	
	assign QN = ~Q;
		
endmodule

//////////////////////////////////////////////////////////////////////////////////

module DLH_X1(
    input  D,
	input  G,
    output reg Q = 1'b0,
    output QN
    );

	always @(D or G) 
	begin
		if (G)
			Q <= D; 
	end
	
	assign QN = ~Q;
		
endmodule

//////////////////////////////////////////////////////////////////////////////////

module Latch_X(
    input  E,
	 input  D,
    output reg Q = 1'b0,
    output QN
    );

	always @(E) 
	begin
		if (E)
			Q <= D; 
	end
	
	assign QN = ~Q;
		
endmodule

//////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////

module BUF_X1(
    input  A,
    output Z
    );

	assign Z = A;
		
endmodule

//////////////////////////////////////////////////////////////////////////////////

module INV_X1(
    input  A,
    output ZN
    );

 assign ZN = ~A;

endmodule

module INV_X2(
    input  A,
    output ZN
    );

 assign ZN = ~A;

endmodule

module INV_X4(
    input  A,
    output ZN
    );

 assign ZN = ~A;

endmodule

module INV_X8(
    input  A,
    output ZN
    );

 assign ZN = ~A;

endmodule

module INV_X16(
    input  A,
    output ZN
    );

 assign ZN = ~A;

endmodule

module INV_X32(
    input  A,
    output ZN
    );

 assign ZN = ~A;

endmodule

//////////////////////////////////////////////////////////////////////////////////

module AND_gate #(
  parameter N = 1
)(
  input  wire [N-1:0] A1, 
  input  wire [N-1:0] A2,
  output wire [N-1:0] ZN
);
  generate
    genvar i;
    for (i = 0; i < N; i = i + 1) begin: fanout
      AND2_X1 nang45_and (.A1(A1[i]), .A2(A2[i]), .ZN(ZN[i]));
    end
  endgenerate
endmodule

module AND2_X1(
    input  A1,
	 input  A2,
    output ZN
    );

 assign ZN = A1 & A2;

endmodule

module AND2_X2(
    input  A1,
	 input  A2,
    output ZN
    );

 assign ZN = A1 & A2;

endmodule

module AND2_X3(
    input  A1,
	 input  A2,
    output ZN
    );

 assign ZN = A1 & A2;

endmodule

module AND2_X4(
    input  A1,
	 input  A2,
    output ZN
    );

 assign ZN = A1 & A2;

endmodule

//////////////////////////////////////////////////////////////////////////////////

module AND3_X1(
    input  A1,
	 input  A2,
	 input  A3,
    output ZN
    );

 assign ZN = A1 & A2 & A3;

endmodule

module AND3_X2(
    input  A1,
	 input  A2,
	 input  A3,
    output ZN
    );

 assign ZN = A1 & A2 & A3;

endmodule

module AND3_X4(
    input  A1,
	 input  A2,
	 input  A3,
    output ZN
    );

 assign ZN = A1 & A2 & A3;

endmodule

//////////////////////////////////////////////////////////////////////////////////

module AND4_X1(
    input  A1,
	 input  A2,
	 input  A3,
	 input  A4,
    output ZN
    );

 assign ZN = A1 & A2 & A3 & A4;

endmodule

module AND4_X2(
    input  A1,
	 input  A2,
	 input  A3,
	 input  A4,
    output ZN
    );

 assign ZN = A1 & A2 & A3 & A4;

endmodule

//////////////////////////////////////////////////////////////////////////////////

module XOR2_X1(
    input  A,
	 input  B,
    output Z
    );

 assign Z= A ^ B;

endmodule

module XOR2_X2(
    input  A,
	 input  B,
    output Z
    );

 assign Z= A ^ B;

endmodule

module XOR2_X4(
    input  A,
	 input  B,
    output Z
    );

 assign Z= A ^ B;

endmodule


//////////////////////////////////////////////////////////////////////////////////

module XNOR2_X1(
    input  A,
	 input  B,
    output ZN
    );

 assign ZN= ~(A ^ B);

endmodule

module XNOR2_X2(
    input  A,
	 input  B,
    output ZN
    );

 assign ZN= ~(A ^ B);

endmodule

module XnOR2_X4(
    input  A,
	 input  B,
    output ZN
    );

 assign ZN= ~(A ^ B);

endmodule

//////////////////////////////////////////////////////////////////////////////////

module OR2_X1(
    input  A1,
	 input  A2,
    output ZN
    );

 assign ZN= A1 | A2;

endmodule

module OR2_X2(
    input  A1,
	 input  A2,
    output ZN
    );

 assign ZN= A1 | A2;

endmodule

module OR2_X4(
    input  A1,
	 input  A2,
    output ZN
    );

 assign ZN= A1 | A2;

endmodule

//////////////////////////////////////////////////////////////////////////////////

module OR3_X1(
    input  A1,
	 input  A2,
	 input  A3,
    output ZN
    );

 assign ZN= A1 | A2 | A3;

endmodule

module OR3_X2(
    input  A1,
	 input  A2,
	 input  A3,
    output ZN
    );

 assign ZN= A1 | A2 | A3;

endmodule

module OR3_X4(
    input  A1,
	 input  A2,
	 input  A3,
    output ZN
    );

 assign ZN= A1 | A2 | A3;

endmodule

//////////////////////////////////////////////////////////////////////////////////

module OR4_X1(
    input  A1,
	 input  A2,
	 input  A3,
	 input  A4,
    output ZN
    );

 assign ZN= A1 | A2 | A3 | A4;

endmodule

module OR4_X2(
    input  A1,
	 input  A2,
	 input  A3,
	 input  A4,
    output ZN
    );

 assign ZN= A1 | A2 | A3 | A4;

endmodule

module OR4_X4(
    input  A1,
	 input  A2,
	 input  A3,
	 input  A4,
    output ZN
    );

 assign ZN= A1 | A2 | A3 | A4;

endmodule

//////////////////////////////////////////////////////////////////////////////////

module NOR2_X1(
    input  A1,
	 input  A2,
    output ZN
    );

 assign ZN= ~(A1 | A2);

endmodule

module NOR2_X2(
    input  A1,
	 input  A2,
    output ZN
    );

 assign ZN= ~(A1 | A2);

endmodule

module NOR2_X4(
    input  A1,
	 input  A2,
    output ZN
    );

 assign ZN= ~(A1 | A2);

endmodule

//////////////////////////////////////////////////////////////////////////////////

module NOR3_X1(
    input  A1,
	 input  A2,
	 input  A3,
    output ZN
    );

 assign ZN= ~(A1 | A2 | A3);

endmodule

module NOR3_X2(
    input  A1,
	 input  A2,
	 input  A3,
    output ZN
    );

 assign ZN= ~(A1 | A2 | A3);

endmodule

module NOR3_X4(
    input  A1,
	 input  A2,
	 input  A3,
    output ZN
    );

 assign ZN= ~(A1 | A2 | A3);

endmodule

//////////////////////////////////////////////////////////////////////////////////

module NOR4_X1(
    input  A1,
	 input  A2,
	 input  A3,
	 input  A4,
    output ZN
    );

 assign ZN= ~(A1 | A2 | A3 | A4);

endmodule

module NOR4_X2(
    input  A1,
	 input  A2,
	 input  A3,
	 input  A4,
    output ZN
    );

 assign ZN= ~(A1 | A2 | A3 | A4);

endmodule

module NOR4_X4(
    input  A1,
	 input  A2,
	 input  A3,
	 input  A4,
    output ZN
    );

 assign ZN= ~(A1 | A2 | A3 | A4);

endmodule

//////////////////////////////////////////////////////////////////////////////////

module NAND2_X1(
    input  A1,
	 input  A2,
    output ZN
    );

 assign ZN= ~(A1 & A2);

endmodule

module NAND2_X2(
    input  A1,
	 input  A2,
    output ZN
    );

 assign ZN= ~(A1 & A2);

endmodule

module NAND2_X4(
    input  A1,
	 input  A2,
    output ZN
    );

 assign ZN= ~(A1 & A2);

endmodule

//////////////////////////////////////////////////////////////////////////////////

module NAND3_X1(
    input  A1,
	 input  A2,
	 input  A3,
    output ZN
    );

 assign ZN= ~(A1 & A2 & A3);

endmodule


module NAND3_X2(
    input  A1,
	 input  A2,
	 input  A3,
    output ZN
    );

 assign ZN= ~(A1 & A2 & A3);

endmodule


module NAND3_X4(
    input  A1,
	 input  A2,
	 input  A3,
    output ZN
    );

 assign ZN= ~(A1 & A2 & A3);

endmodule

//////////////////////////////////////////////////////////////////////////////////

module NAND4_X1(
    input  A1,
	 input  A2,
	 input  A3,
	 input  A4,
    output ZN
    );

 assign ZN= ~(A1 & A2 & A3 & A4);

endmodule

module NAND4_X2(
    input  A1,
	 input  A2,
	 input  A3,
	 input  A4,
    output ZN
    );

 assign ZN= ~(A1 & A2 & A3 & A4);

endmodule

module NAND4_X4(
    input  A1,
	 input  A2,
	 input  A3,
	 input  A4,
    output ZN
    );

 assign ZN= ~(A1 & A2 & A3 & A4);

endmodule

//////////////////////////////////////////////////////////////////////////////////

module DFF_X1(
    input  D,
    input  CK,
    output reg Q = 1'b0,
    output QN
    );

	always @(posedge CK) 
	begin
		Q <= D; 
	end 
	
	assign QN = ~Q;
	
endmodule

//////////////////////////////////////////////////////////////////////////////////

module DFF_X2(
    input  D,
    input  CK,
    output reg Q = 1'b0,
    output QN
    );

	always @(posedge CK) 
	begin
		Q <= D; 
	end 
	
	assign QN = ~Q;
	
endmodule

//////////////////////////////////////////////////////////////////////////////////

module DFF_X4(
    input  D,
    input  CK,
    output reg Q = 1'b0,
    output QN
    );

	always @(posedge CK) 
	begin
		Q <= D; 
	end 
	
	assign QN = ~Q;
	
endmodule


//////////////////////////////////////////////////////////////////////////////////

module MUX2_X1(
    input  S,
	 input  A,
	 input  B,
    output Z
    );

 assign Z = ((~S) & A) | (S & B);

endmodule

module MUX2_X2(
    input  S,
	 input  A,
	 input  B,
    output Z
    );

 assign Z = ((~S) & A) | (S & B);

endmodule

//////////////////////////////////////////////////////////////////////////////////

module prim_clock_gating (
  input  clk_i,
  input  en_i,
  input  test_en_i,
  output clk_o
);


  BUFGCE #(
    .SIM_DEVICE("7SERIES")
  ) u_bufgce (
    .I (clk_i),
    .CE(en_i | test_en_i),
    .O (clk_o)
  ); 
endmodule

module prim_buf #(
  parameter Width = 1
) (
  input [Width-1:0] in_i,
  output [Width-1:0] out_o
);

  assign out_o = in_i;

endmodule

module DFFE_cell #(
  parameter N = 1
)(
  input  wire         CK,
  input  wire [N-1:0] D, 
  input  wire         EN, 
  input  wire         RST_N,
  output wire [N-1:0] Q,
  output wire [N-1:0] QN
);

generate 
  genvar i;
    for (i = 0; i < N; i = i + 1) begin: fanout
      FDRE #(
        .INIT(1'b0)) 
      en_reg (
        .C(CK),
        .CE(EN),
        .D(D[i]),
        .Q(Q[i]),
        .R(~RST_N)
      );
    end
    assign QN = ~Q;
endgenerate
endmodule

module DFFR_cell #(
  parameter N = 1
)(
  input  wire         CK,
  input  wire [N-1:0] D, 
  input  wire         RN, 
  output wire [N-1:0] Q,
  output wire [N-1:0] QN
);
  generate
    genvar i;
    for (i = 0; i < N; i = i + 1) begin: fanout
      DFFR_X2 nang45_dff (.D(D[i]), .CK(CK), .RN(RN), .Q(Q[i]), .QN(QN[i]));
    end
  endgenerate
endmodule
`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 14.11.2025 15:13:43
// Design Name: 
// Module Name: wallace_multiplier
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


`timescale 1ns / 1ps

module comp7_3 (
  input  [6:0] x,
  output      sum,
  output      c1,
  output      c2
);
wire s1, c1a, s2, c1b, s3, c1c, sc, cc;
full_adder fa1 (.a(x[0]), .b(x[1]), .cin(x[2]), .sum(s1), .carry(c1a));
full_adder fa2 (.a(x[3]), .b(x[4]), .cin(x[5]), .sum(s2), .carry(c1b));
full_adder fa3 (.a(s1),  .b(s2),  .cin(x[6]),  .sum(s3), .carry(c1c));
full_adder fa4 (.a(c1a), .b(c1b), .cin(c1c), .sum(sc), .carry(cc));
assign sum = s3;
assign c1  = sc;
assign c2  = cc;
endmodule

module csa3_2 (
  input  a, b, cin,
  output sum, cout
);
assign sum  = a ^ b ^ cin;
assign cout = (a & b) | (b & cin) | (cin & a);
endmodule

module kogge32_pipelined (
  input          clk,
  input          rst_n,
  input  [31:0]  A,
  input  [31:0]  B,
  output reg [31:0] SUM
);
wire [31:0] g0, p0;
assign g0 = A & B;
assign p0 = A ^ B;

wire [31:0] g1, p1;
wire [31:0] g2, p2;
wire [31:0] g3, p3;
wire [31:0] g4, p4;
wire [31:0] g5, p5;
genvar i;
generate
  for (i = 0; i < 32; i = i + 1) begin : lvl1
    if (i == 0) begin
      assign g1[i] = g0[i];
      assign p1[i] = p0[i];
    end else begin
      assign g1[i] = g0[i] | (p0[i] & g0[i-1]);
      assign p1[i] = p0[i] & p0[i-1];
    end
  end
endgenerate

generate
  for (i = 0; i < 32; i = i + 1) begin : lvl2
    if (i < 2) begin
      assign g2[i] = g1[i];
      assign p2[i] = p1[i];
    end else begin
      assign g2[i] = g1[i] | (p1[i] & g1[i-2]);
      assign p2[i] = p1[i] & p1[i-2];
    end
  end
endgenerate

generate
  for (i = 0; i < 32; i = i + 1) begin : lvl3
    if (i < 4) begin
      assign g3[i] = g2[i];
      assign p3[i] = p2[i];
    end else begin
      assign g3[i] = g2[i] | (p2[i] & g2[i-4]);
      assign p3[i] = p2[i] & p2[i-4];
    end
  end
endgenerate

generate
  for (i = 0; i < 32; i = i + 1) begin : lvl4
    if (i < 8) begin
      assign g4[i] = g3[i];
      assign p4[i] = p3[i];
    end else begin
      assign g4[i] = g3[i] | (p3[i] & g3[i-8]);
      assign p4[i] = p3[i] & p3[i-8];
    end
  end
endgenerate

generate
  for (i = 0; i < 32; i = i + 1) begin : lvl5
    if (i < 16) begin
      assign g5[i] = g4[i];
      assign p5[i] = p4[i];
    end else begin
      assign g5[i] = g4[i] | (p4[i] & g4[i-16]);
      assign p5[i] = p4[i] & p4[i-16];
    end
  end
endgenerate

reg [32:0] carry;
integer j;
always @(*) begin
  carry[0] = 1'b0;
  for (j = 0; j < 32; j = j + 1) begin
    carry[j+1] = g5[j] | (p5[j] & carry[j]);
  end
end

wire [31:0] sum_comb;
generate
  for (i = 0; i < 32; i = i + 1) begin : sum_build
    assign sum_comb[i] = p0[i] ^ carry[i];
  end
endgenerate

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) SUM <= 32'd0;
  else SUM <= sum_comb;
end

endmodule

module wallace_multiplier (
  input         clk,
  input         rst_n,
  input  [15:0] A,
  input  [15:0] B,
  output reg [31:0] P
);
wire [31:0] a32;
assign a32 = {16'd0, A};

wire [31:0] pp [0:15];
genvar gi;
generate
  for (gi = 0; gi < 16; gi = gi + 1) begin : GEN_PP
    wire [31:0] mask = {32{B[gi]}};
    assign pp[gi] = (a32 << gi) & mask;
  end
endgenerate

reg [31:0] pp_reg [0:15];
integer k;
always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    for (k = 0; k < 16; k = k + 1) pp_reg[k] <= 32'd0;
  end else begin
    for (k = 0; k < 16; k = k + 1) pp_reg[k] <= pp[k];
  end
end

wire [31:0] stage1_sum, stage1_c1, stage1_c2;
generate
  for (gi = 0; gi < 32; gi = gi + 1) begin : STAGE1_COMPRESS
    wire [6:0] in_bits;
    wire s, c1, c2;
    assign in_bits = {pp_reg[6][gi], pp_reg[5][gi], pp_reg[4][gi],
                      pp_reg[3][gi], pp_reg[2][gi], pp_reg[1][gi], pp_reg[0][gi]};
    comp7_3 c73_1 (.x(in_bits), .sum(s), .c1(c1), .c2(c2));
    assign stage1_sum[gi] = s;
    assign stage1_c1[gi]  = c1;
    assign stage1_c2[gi]  = c2;
  end
endgenerate

wire [31:0] stage1_c1_shifted, stage1_c2_shifted;
assign stage1_c1_shifted = {stage1_c1[30:0], 1'b0};
assign stage1_c2_shifted = {stage1_c2[29:0], 2'b0};

reg [31:0] s1_sum_reg, s1_c1_reg, s1_c2_reg;
always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    s1_sum_reg <= 32'd0; s1_c1_reg <= 32'd0; s1_c2_reg <= 32'd0;
  end else begin
    s1_sum_reg <= stage1_sum;
    s1_c1_reg  <= stage1_c1_shifted;
    s1_c2_reg  <= stage1_c2_shifted;
  end
end

wire [31:0] stage2_sum, stage2_c1, stage2_c2;
generate
  for (gi = 0; gi < 32; gi = gi + 1) begin : STAGE2_COMPRESS
    wire [6:0] in_bits;
    wire s, c1, c2;
    assign in_bits = {pp_reg[13][gi], pp_reg[12][gi], pp_reg[11][gi],
                      pp_reg[10][gi], pp_reg[9][gi],  pp_reg[8][gi],  pp_reg[7][gi]};
    comp7_3 c73_2 (.x(in_bits), .sum(s), .c1(c1), .c2(c2));
    assign stage2_sum[gi] = s;
    assign stage2_c1[gi]  = c1;
    assign stage2_c2[gi]  = c2;
  end
endgenerate

wire [31:0] stage2_c1_shifted, stage2_c2_shifted;
assign stage2_c1_shifted = {stage2_c1[30:0], 1'b0};
assign stage2_c2_shifted = {stage2_c2[29:0], 2'b0};

reg [31:0] s2_sum_reg, s2_c1_reg, s2_c2_reg;
always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    s2_sum_reg <= 32'd0; s2_c1_reg <= 32'd0; s2_c2_reg <= 32'd0;
  end else begin
    s2_sum_reg <= stage2_sum;
    s2_c1_reg  <= stage2_c1_shifted;
    s2_c2_reg  <= stage2_c2_shifted;
  end
end

wire [31:0] stage3_sum, stage3_c1, stage3_c2, stage3_remaining;
generate
  for (gi = 0; gi < 32; gi = gi + 1) begin : STAGE3_COMPRESS
    wire [6:0] in_bits;
    wire s, c1, c2;
    assign in_bits = {s1_sum_reg[gi], s1_c1_reg[gi], s1_c2_reg[gi],
                      s2_sum_reg[gi], s2_c1_reg[gi], s2_c2_reg[gi], pp_reg[14][gi]};
    comp7_3 c73_3 (.x(in_bits), .sum(s), .c1(c1), .c2(c2));
    assign stage3_sum[gi]       = s;
    assign stage3_c1[gi]        = c1;
    assign stage3_c2[gi]        = c2;
    assign stage3_remaining[gi] = pp_reg[15][gi];
  end
endgenerate

wire [31:0] stage3_c1_shifted, stage3_c2_shifted;
assign stage3_c1_shifted = {stage3_c1[30:0], 1'b0};
assign stage3_c2_shifted = {stage3_c2[29:0], 2'b0};

reg [31:0] s3_sum_reg, s3_c1_reg, s3_c2_reg, s3_rem_reg;
always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    s3_sum_reg <= 32'd0; s3_c1_reg <= 32'd0; s3_c2_reg <= 32'd0; s3_rem_reg <= 32'd0;
  end else begin
    s3_sum_reg <= stage3_sum;
    s3_c1_reg  <= stage3_c1_shifted;
    s3_c2_reg  <= stage3_c2_shifted;
    s3_rem_reg <= stage3_remaining;
  end
end

wire [31:0] stage4_sum, stage4_carry, stage4_remaining;
generate
  for (gi = 0; gi < 32; gi = gi + 1) begin : STAGE4_COMPRESS
    wire s, c;
    csa3_2 csa4 (.a(s3_sum_reg[gi]), .b(s3_c1_reg[gi]), .cin(s3_c2_reg[gi]), .sum(s), .cout(c));
    assign stage4_sum[gi]       = s;
    assign stage4_carry[gi]     = c;
    assign stage4_remaining[gi] = s3_rem_reg[gi];
  end
endgenerate

wire [31:0] stage4_carry_shifted;
assign stage4_carry_shifted = {stage4_carry[30:0], 1'b0};

reg [31:0] s4_sum_reg, s4_carry_reg, s4_rem_reg;
always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    s4_sum_reg <= 32'd0; s4_carry_reg <= 32'd0; s4_rem_reg <= 32'd0;
  end else begin
    s4_sum_reg   <= stage4_sum;
    s4_carry_reg <= stage4_carry_shifted;
    s4_rem_reg   <= stage4_remaining;
  end
end

wire [31:0] final_sum, final_carry;
generate
  for (gi = 0; gi < 32; gi = gi + 1) begin : STAGE5_COMPRESS
    wire s, c;
    csa3_2 csa5 (.a(s4_sum_reg[gi]), .b(s4_carry_reg[gi]), .cin(s4_rem_reg[gi]), .sum(s), .cout(c));
    assign final_sum[gi]  = s;
    assign final_carry[gi]= c;
  end
endgenerate

wire [31:0] final_carry_shifted;
assign final_carry_shifted = {final_carry[30:0], 1'b0};

reg [31:0] SumRow_reg, CarryRow_reg;
always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    SumRow_reg  <= 32'd0; CarryRow_reg <= 32'd0;
  end else begin
    SumRow_reg   <= final_sum;
    CarryRow_reg <= final_carry_shifted;
  end
end

wire [31:0] kogge_result;
kogge32_pipelined ksa (.clk(clk), .rst_n(rst_n), .A(SumRow_reg), .B(CarryRow_reg), .SUM(kogge_result));

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) P <= 32'd0;
  else P <= kogge_result;
   
   end
   
   endmodule

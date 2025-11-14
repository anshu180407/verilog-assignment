`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 14.11.2025 15:13:24
// Design Name: 
// Module Name: array_multiplier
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

module array_multiplier #(parameter N=16)(
  input [N-1:0] A,
  input [N-1:0] B, 
  output [2*N-1:0] P
);
 wire [15:0] pp[15:0];
    wire [31:0] sum[15:0];
    wire [31:0] carry[15:0];
    genvar i, j;

    // Generate partial products
 generate
      for (i = 0; i < 16; i = i + 1) begin
         for (j = 0; j < 16; j = j + 1)begin
           assign pp[i][j] = A[j] & B[i];
        end
        end
 endgenerate

 assign sum[0] = {16'b0, pp[0]};

  generate
     for (i = 1; i < 16; i = i + 1) begin : ADD_ROWS
        wire [31:0] shifted_pp = { {16{1'b0}}, pp[i] } << i;
        wire [31:0] temp_sum;
        wire [31:0] temp_carry;

   for (j = 0; j < 32; j = j + 1) begin : BIT_ADD
       if (j == 0)
        half_adder ha(sum[i-1][j], shifted_pp[j], temp_sum[j], temp_carry[j]);
        else
          FA fa(sum[i-1][j], shifted_pp[j], temp_carry[j-1],
         temp_sum[j], temp_carry[j]);
            end

        assign sum[i] = temp_sum;
        assign carry[i] = temp_carry;
        end
    endgenerate

    assign P = sum[15];
endmodule


module half_adder(
    input a, b,
    output sum, carry
);
    assign sum = a ^ b;
    assign carry = a & b;
endmodule

module FA(
    input a, b, cin,
    output sum, carry
);
    assign sum = a ^ b ^ cin;
    assign carry = (a & b) | (b & cin) | (a & cin);
endmodule
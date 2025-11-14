`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 14.11.2025 15:14:24
// Design Name: 
// Module Name: array_multiplier_tb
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

module array_multiplier_tb();
parameter N = 16;
reg  [N-1:0] A, B;
wire [2*N-1:0] P;

array_multiplier uut1 (
    .A(A),
    .B(B),
    .P(P)
);

integer error = 0;

initial begin
    A = 0;
    B = 0;

    #10 A = 16'd0;      B = 16'd0;      #10 if(P !== A*B) error = error + 1;
    #10 A = 16'd2;      B = 16'd3;      #10 if(P !== A*B) error = error + 1;
    #10 A = 16'd3;      B = 16'd5;      #10 if(P !== A*B) error = error + 1;
    #10 A = 16'd12;     B = 16'd3;      #10 if(P !== A*B) error = error + 1;
    #10 A = 16'd15;     B = 16'd15;     #10 if(P !== A*B) error = error + 1;
    #10 A = 16'd16;     B = 16'd25;     #10 if(P !== A*B) error = error + 1;
    #10 A = 16'd35;     B = 16'd10;     #10 if(P !== A*B) error = error + 1;
    #10 A = 16'd100;    B = 16'd16;     #10 if(P !== A*B) error = error + 1;
    #10 A = 16'd255;    B = 16'd255;    #10 if(P !== A*B) error = error + 1;

    // ***** new test vector you asked for *****
    #10 A = 16'hFFFF;   B = 16'h0001;   #10 if(P !== A*B) error = error + 1;

    #10;
    $display("Testbench completed with %d errors", error);
    $finish;
end

endmodule

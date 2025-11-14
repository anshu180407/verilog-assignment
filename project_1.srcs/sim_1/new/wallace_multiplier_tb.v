`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 14.11.2025 15:14:43
// Design Name: 
// Module Name: wallace_multiplier_tb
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
module wallace_multiplier_tb;

reg         clk;
reg         rst_n;
reg  [15:0] A_in;
reg  [15:0] B_in;
wire [31:0] P_out;
reg  [31:0] expected;
integer pass_count;
integer fail_count;
integer i;
integer rnd;

/* locals used by the task */
reg  [15:0] a_l;
reg  [15:0] b_l;
reg  [31:0] exp_l;
integer     wait_cycles;

wallace_multiplier dut (
  .clk   (clk),
  .rst_n (rst_n),
  .A     (A_in),
  .B     (B_in),
  .P     (P_out)
);

initial clk = 0;
always #5 clk = ~clk;

task apply_and_check;
  input [15:0] a_val;
  input [15:0] b_val;
  begin
    a_l = a_val;
    b_l = b_val;
    A_in = a_l;
    B_in = b_l;
    exp_l = a_l * b_l;

    wait_cycles = 16; /* adjust up if your design has more pipeline stages */
    repeat (wait_cycles) @(posedge clk);

    expected = exp_l;
    if (P_out === exp_l) begin
      pass_count = pass_count + 1;
      $display("[PASS] A=0x%04h B=0x%04h P=0x%08h Expected=0x%08h", a_l, b_l, P_out, exp_l);
    end else begin
      fail_count = fail_count + 1;
      $display("[FAIL] A=0x%04h B=0x%04h P=0x%08h Expected=0x%08h", a_l, b_l, P_out, exp_l);
    end
  end
endtask

initial begin
  pass_count = 0;
  fail_count = 0;
  rst_n = 0;
  A_in = 16'd0;
  B_in = 16'd0;
  repeat (4) @(posedge clk); /* hold reset for a few clocks */
  rst_n = 1;
  @(posedge clk);

  /* deterministic vectors */
  apply_and_check(16'h0003, 16'h0007);
  apply_and_check(16'h0010, 16'h0004);
  apply_and_check(16'h00FF, 16'h0002);
  apply_and_check(16'h1234, 16'h0005);
  apply_and_check(16'hAAAA, 16'h000F);
  apply_and_check(16'hFFFF, 16'h0001);
  apply_and_check(16'h10FF, 16'h00F0);
  apply_and_check(16'h0F0F, 16'hF0F0);
  apply_and_check(16'hABCD, 16'h00FF);
  apply_and_check(16'h7FFF, 16'h0002);
  apply_and_check(16'h8000, 16'h0002);
  apply_and_check(16'h00A5, 16'h00B6);

  /* randomized tests */
  for (i = 0; i < 20; i = i + 1) begin
    rnd = $random;
    apply_and_check(rnd & 16'hFFFF, $random & 16'hFFFF);
  end

  $display("SIMULATION SUMMARY: PASS=%0d FAIL=%0d", pass_count, fail_count);
  $finish;
end

endmodule


// irr_counter.v -- YOU write this.
// Counter 001 -> 010 -> 101 -> 111 -> 001 ... (q = Q2 Q1 Q0) from IC 74112 JK flip-flops (+ gates if needed). pre_n[i] / clr_n[i] go straight to PRE_n / CLR_n of the flip-flop that drives q[i].
`timescale 1ns/1ps
module irr_counter(input clk, input [2:0] pre_n, input [2:0] clr_n, output [2:0] q);

  // J2 = K2 = Q1, J1 = K1 = 1, J0 = 1, K0 = ~Q2 (no gates needed: ~Q2 is the Q_n pin)
  wire q2_n;

  ic74112 U1 (.J1(q[1]), .K1(q[1]), .CLK1(clk), .PRE1_n(pre_n[2]), .CLR1_n(clr_n[2]), .Q1(q[2]), .Q1_n(q2_n),
              .J2(1'b1), .K2(1'b1), .CLK2(clk), .PRE2_n(pre_n[1]), .CLR2_n(clr_n[1]), .Q2(q[1]), .Q2_n());
  ic74112 U2 (.J1(1'b1), .K1(q2_n), .CLK1(clk), .PRE1_n(pre_n[0]), .CLR1_n(clr_n[0]), .Q1(q[0]), .Q1_n(),
              .J2(1'b0), .K2(1'b0), .CLK2(1'b0), .PRE2_n(1'b1), .CLR2_n(1'b1), .Q2(), .Q2_n());

endmodule

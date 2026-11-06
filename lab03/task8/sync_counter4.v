// sync_counter4.v -- YOU write this.
// 4-bit SYNCHRONOUS up counter from IC 7474 D flip-flops and gate chips in chips.v. q[0] is the LSB. clr_n (active LOW) clears all flip-flops.
`timescale 1ns/1ps
module sync_counter4(input clk, input clr_n, output [3:0] q);

  // D0 = ~Q0, D1 = Q1 ^ Q0, D2 = Q2 ^ (Q1 Q0), D3 = Q3 ^ (Q2 Q1 Q0)
  wire d0, d1, d2, d3, and10, and210;

  ic7408 UAND (.A1(q[0]),  .B1(q[1]), .Y1(and10),
               .A2(and10), .B2(q[2]), .Y2(and210),
               .A3(1'b0), .B3(1'b0), .A4(1'b0), .B4(1'b0));
  ic7486 UXOR (.A1(q[1]), .B1(q[0]),   .Y1(d1),
               .A2(q[2]), .B2(and10),  .Y2(d2),
               .A3(q[3]), .B3(and210), .Y3(d3),
               .A4(1'b0), .B4(1'b0));
  ic7474 UFF0 (.D1(d0), .CLK1(clk), .PRE1_n(1'b1), .CLR1_n(clr_n), .Q1(q[0]), .Q1_n(d0),
               .D2(d1), .CLK2(clk), .PRE2_n(1'b1), .CLR2_n(clr_n), .Q2(q[1]), .Q2_n());
  ic7474 UFF1 (.D1(d2), .CLK1(clk), .PRE1_n(1'b1), .CLR1_n(clr_n), .Q1(q[2]), .Q1_n(),
               .D2(d3), .CLK2(clk), .PRE2_n(1'b1), .CLR2_n(clr_n), .Q2(q[3]), .Q2_n());

endmodule

// det0101_df.v -- YOU write this.
// Mealy detector for 0101 (overlapping), DATAFLOW style (equations + dff instances).
`timescale 1ns/1ps
module det0101_df(input clk, input rst_n, input x, output y);

  // State encoding Q1 Q0: S0 = 00 (nothing), S1 = 01 ("0"), S2 = 10 ("01"), S3 = 11 ("010")
  wire q1, q0, d1, d0;

  assign d1 = (x & q0) | (~x & q1 & ~q0);
  assign d0 = ~x;
  assign y  = x & q1 & q0;

  dff FF1 (.clk(clk), .rst_n(rst_n), .d(d1), .q(q1));
  dff FF0 (.clk(clk), .rst_n(rst_n), .d(d0), .q(q0));

endmodule

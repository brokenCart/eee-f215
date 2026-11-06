// det_df.v -- YOU write this.
// Mealy detector for 0110 (overlapping), DATAFLOW style: assign statements for the next-state and output equations, plus two instances of dff (dff.v).
`timescale 1ns/1ps
module det_df(input clk, input rst_n, input x, output y);

  // State encoding Q1 Q0: S0 = 00 (nothing), S1 = 01 ("0"), S2 = 10 ("01"), S3 = 11 ("011")
  wire q1, q0, d1, d0;

  assign d1 = x & (q1 ^ q0);
  assign d0 = ~x | (q1 & ~q0);
  assign y  = ~x & q1 & q0;

  dff FF1 (.clk(clk), .rst_n(rst_n), .d(d1), .q(q1));
  dff FF0 (.clk(clk), .rst_n(rst_n), .d(d0), .q(q0));

endmodule

// counter16.v -- YOU write this.
// 0-15 ripple counter: ONE IC 7493 and nothing else. q = {QD,QC,QB,QA}. rst (active HIGH) clears the count.
`timescale 1ns/1ps
module counter16(input clk, input rst, output [3:0] q);

  ic7493 U1 (.CKA_n(clk), .CKB_n(q[0]), .R01(rst), .R02(rst),
             .QA(q[0]), .QB(q[1]), .QC(q[2]), .QD(q[3]));

endmodule

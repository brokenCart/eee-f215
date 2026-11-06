// bcd_counter.v -- YOU write this.
// 0-9 (BCD) counter: ONE IC 7493 plus gates from chips.v. q = {QD,QC,QB,QA}. rst (active HIGH) clears the count.
`timescale 1ns/1ps
module bcd_counter(input clk, input rst, output [3:0] q);

  wire is10, r;   // is10 = QD & QB (first reached at count 10); r = rst | is10

  ic7408 UAND (.A1(q[3]), .B1(q[1]), .Y1(is10),
               .A2(1'b0), .B2(1'b0), .A3(1'b0), .B3(1'b0), .A4(1'b0), .B4(1'b0));
  ic7432 UOR  (.A1(is10), .B1(rst), .Y1(r),
               .A2(1'b0), .B2(1'b0), .A3(1'b0), .B3(1'b0), .A4(1'b0), .B4(1'b0));
  ic7493 U1   (.CKA_n(clk), .CKB_n(q[0]), .R01(r), .R02(r),
               .QA(q[0]), .QB(q[1]), .QC(q[2]), .QD(q[3]));

endmodule

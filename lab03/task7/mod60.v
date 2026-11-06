// mod60.v -- YOU write this.
// Seconds counter 00-59 from two IC 7493 (+ gates from chips.v). rst (active HIGH) clears both digits.
`timescale 1ns/1ps
module mod60(input clk, input rst, output [3:0] units, output [2:0] tens);

  // Units: clear at 10 (QD & QB) or rst. Tens: clocked by units QD, clear at 6 (QC & QB) or rst.
  wire u_is10, t_is6, r_u, r_t, t_qd_unused;

  ic7408 UAND (.A1(units[3]), .B1(units[1]), .Y1(u_is10),
               .A2(tens[2]),  .B2(tens[1]),  .Y2(t_is6),
               .A3(1'b0), .B3(1'b0), .A4(1'b0), .B4(1'b0));
  ic7432 UOR  (.A1(u_is10), .B1(rst), .Y1(r_u),
               .A2(t_is6),  .B2(rst), .Y2(r_t),
               .A3(1'b0), .B3(1'b0), .A4(1'b0), .B4(1'b0));
  ic7493 UUNITS (.CKA_n(clk), .CKB_n(units[0]), .R01(r_u), .R02(r_u),
                 .QA(units[0]), .QB(units[1]), .QC(units[2]), .QD(units[3]));
  ic7493 UTENS  (.CKA_n(units[3]), .CKB_n(tens[0]), .R01(r_t), .R02(r_t),
                 .QA(tens[0]), .QB(tens[1]), .QC(tens[2]), .QD(t_qd_unused));

endmodule

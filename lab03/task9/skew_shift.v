// skew_shift.v -- YOU write this.
// Two-stage shift register (one IC 7474). Flip-flop 1 is clocked by clk. Flip-flop 2 is clocked by clk delayed through N buffers (IC 7408 gates with both inputs tied together), built with a generate loop.
`timescale 1ns/1ps
module skew_shift #(parameter N = 0) (input clk, input clr_n, input d, output q1, output q2);

  wire [N:0] c;     // c[0] = clk, c[i] = clk after i buffers
  assign c[0] = clk;

  genvar i;
  generate
    for (i = 0; i < N; i = i + 1) begin : buf_chain
      ic7408 UBUF (.A1(c[i]), .B1(c[i]), .Y1(c[i+1]),
                   .A2(1'b0), .B2(1'b0), .A3(1'b0), .B3(1'b0), .A4(1'b0), .B4(1'b0));
    end
  endgenerate

  ic7474 UFF (.D1(d),  .CLK1(clk),  .PRE1_n(1'b1), .CLR1_n(clr_n), .Q1(q1), .Q1_n(),
              .D2(q1), .CLK2(c[N]), .PRE2_n(1'b1), .CLR2_n(clr_n), .Q2(q2), .Q2_n());

endmodule

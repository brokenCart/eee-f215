// det0101_beh.v -- YOU write this.
// Mealy detector for 0101 (overlapping), BEHAVIOURAL style.
`timescale 1ns/1ps
module det0101_beh(input clk, input rst_n, input x, output reg y);

  localparam S0 = 2'b00,   // no useful history
             S1 = 2'b01,   // seen "0"
             S2 = 2'b10,   // seen "01"
             S3 = 2'b11;   // seen "010"

  reg [1:0] state, next;

  always @(posedge clk or negedge rst_n)
    if (!rst_n) state <= S0;
    else        state <= next;

  always @(*)
    case (state)
      S0:      next = x ? S0 : S1;
      S1:      next = x ? S2 : S1;
      S2:      next = x ? S0 : S3;
      S3:      next = x ? S2 : S1;
      default: next = S0;
    endcase

  always @(*) y = (state == S3) & x;

endmodule

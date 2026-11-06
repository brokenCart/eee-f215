// det_moore.v -- YOU write this.
// MOORE detector for 0110 (overlapping), BEHAVIOURAL style.
`timescale 1ns/1ps
module det_moore(input clk, input rst_n, input x, output reg y);

  localparam S0 = 3'd0,   // no useful history
             S1 = 3'd1,   // seen "0"
             S2 = 3'd2,   // seen "01"
             S3 = 3'd3,   // seen "011"
             S4 = 3'd4;   // seen "0110": output state

  reg [2:0] state, next;

  always @(posedge clk or negedge rst_n)
    if (!rst_n) state <= S0;
    else        state <= next;

  always @(*)
    case (state)
      S0:      next = x ? S0 : S1;
      S1:      next = x ? S2 : S1;
      S2:      next = x ? S3 : S1;
      S3:      next = x ? S0 : S4;
      S4:      next = x ? S2 : S1;   // the final 0 can start the next marker
      default: next = S0;
    endcase

  always @(*) y = (state == S4);

endmodule

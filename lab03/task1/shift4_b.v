// shift4_b.v -- YOU write this.
// The same 4-stage shift register, but using ONLY blocking assignments (=)
// inside ONE always block. It must behave exactly like shift4_nb.
`timescale 1ns/1ps
module shift4_b(input clk, input d, output reg [3:0] q);

  // Last stage first, so each stage reads its neighbour's value from before this edge.
  always @(posedge clk) begin
    q[3] = q[2];
    q[2] = q[1];
    q[1] = q[0];
    q[0] = d;
  end

endmodule

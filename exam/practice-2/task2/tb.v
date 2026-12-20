// tb.v -- Part B1: complete this self-checking testbench for ticket_machine.
// Keep the instance name dut. Do not change model.v.
// It must end by printing one line: RESULT: PASS or RESULT: FAIL
`timescale 1ns/1ps
module tb;
  reg        clk = 0, rst_n = 0, c5 = 0, c10 = 0, cancel = 0;
  wire [4:0] credit;
  wire       vend;
  ticket_machine dut (.clk(clk), .rst_n(rst_n), .c5(c5), .c10(c10), .cancel(cancel),
                      .credit(credit), .vend(vend));

  always #5 clk = ~clk;

  // (a) TODO: instantiate ticket_model (in model.v) as the reference model,
  //     driven by the same inputs as dut.
  wire [4:0] exp_credit;
  wire exp_vend;
  ticket_model model (.clk(clk), .rst_n(rst_n), .c5(c5), .c10(c10), .cancel(cancel), .credit(exp_credit), .vend(exp_vend));

  // (a) TODO: after every clock edge, compare credit and vend of dut with the
  //     model's outputs; on a mismatch add 1 to errors ($display helps debug).
  integer errors = 0;
  always @(posedge clk) begin
    #1
    if (exp_credit !== credit || exp_vend !== vend) begin
      errors = errors + 1;
      $display("t=%0d | expected credit=%0d, vend=%b; got credit=%0d, vend=%b", $time, exp_credit, exp_vend, credit, vend);
    end
  end

  // (b) TODO: test cases. Change inputs only at falling clock edges.
  //     Cases worth trying: 15 made as 5+10, a coin inserted in a vend cycle,
  //     10 + 10, cancel, and a reset pulse between two clock edges.
  initial begin
    #12 rst_n = 1;
    @(negedge clk) c5 = 1;
    @(negedge clk) c5 = 0;

    // 15 made as 5 + 10 -> vend, then back to 0
    @(negedge clk) c10 = 1;
    @(negedge clk) c10 = 0;
    @(negedge clk);

    // coin inserted in a vend cycle: 10 + 5 = 15, then 10 more while vending -> 10 left
    @(negedge clk) c10 = 1;
    @(negedge clk) c10 = 0; c5 = 1;
    @(negedge clk) c5 = 0; c10 = 1;
    @(negedge clk) c10 = 0;

    // 10 + 10 = 20 -> vend, 5 left
    @(negedge clk) c10 = 1;
    @(negedge clk) c10 = 0;
    @(negedge clk);

    // cancel -> credit back to 0
    @(negedge clk) c5 = 1;
    @(negedge clk) c5 = 0; cancel = 1;
    @(negedge clk) cancel = 0;

    // reset pulse between two clock edges -> credit 0 at once
    @(negedge clk) c10 = 1;
    @(negedge clk) c10 = 0;
    #2 rst_n = 0; #2 rst_n = 1;
    @(negedge clk) c5 = 1;
    @(negedge clk) c5 = 0;
    @(negedge clk);

    @(negedge clk); #1;                       // let the last check finish
    if (errors == 0) $display("RESULT: PASS");
    else             $display("RESULT: FAIL");
    $finish;
  end

  // waveform dump for the Run button: keep this block
  string vcd_file;
  initial begin
    if ($value$plusargs("vcd=%s", vcd_file)) begin
      $dumpfile(vcd_file);
      $dumpvars(0, tb);
    end
  end
endmodule

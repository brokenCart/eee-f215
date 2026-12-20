// tb.v -- Part B1: write your self-checking testbench for ticket_machine here.
// Your testbench must end by printing exactly one line:  RESULT: PASS  or  RESULT: FAIL
`timescale 1ns/1ps
module tb;
  reg clk = 0, rst_n = 0, c5 = 0, c10 = 0, cancel = 0;
  wire [4:0] credit;
  wire vend;

  reg [4:0] exp_credit;
  reg exp_vend;
  integer errors = 0, n;

  ticket_machine dut (.clk(clk), .rst_n(rst_n), .c5(c5), .c10(c10), .cancel(cancel), .credit(credit), .vend(vend));

  always #5 clk = ~clk;

  task check;
    begin
      exp_vend = (exp_credit >= 15);
      if (credit !== exp_credit || vend !== exp_vend) begin
        errors = errors + 1;
        $display("MISMATCH t=%0d: credit=%0d vend=%b, expected credit=%0d vend=%b",
                 $time, credit, vend, exp_credit, exp_vend);
      end
    end
  endtask

  task cycle (input i5, input i10, input ican);
    begin
      @(negedge clk);
      c5 = i5; c10 = i10; cancel = ican;
      if (cancel) exp_credit = 0;
      else exp_credit = exp_credit + (c5 ? 5 : 0) + (c10 ? 10 : 0) - ((exp_credit >= 15) ? 15 : 0);
      @(posedge clk); #1;
      check;
    end
  endtask

  always @(negedge rst_n) exp_credit = 0;

  // waveform dump for the Run button: keep this block
  string vcd_file;
  initial begin
    if ($value$plusargs("vcd=%s", vcd_file)) begin
      $dumpfile(vcd_file);
      $dumpvars(0, tb);
    end
  end

  initial begin
    exp_credit = 0;
    #12 rst_n = 1;
    #1 check;                                    // 0 after reset?

    // directed tests: one per line of the spec
    cycle(1,0,0); cycle(1,0,0); cycle(1,0,0);    // 5+5+5 = 15 -> vend
    cycle(0,0,0); cycle(0,0,0);                  // ticket paid, back to 0
    cycle(0,1,0); cycle(0,1,0);                  // 10+10 = 20 -> vend, 5 left
    cycle(0,0,0);
    cycle(1,0,0); cycle(0,1,0);                  // 5+5+10 = 20
    cycle(0,1,0);                                // coin during the vend cycle
    cycle(1,0,0); cycle(0,0,1);                  // cancel -> 0
    cycle(0,1,0);
    cycle(0,0,0);

    #1 rst_n = 0; #2 rst_n = 1;

    cycle(1,0,0);
    cycle(0,0,0);
    cycle(0,0,0);

    if (errors == 0) $display("RESULT: PASS");
    else             $display("RESULT: FAIL");
    $finish;
  end
endmodule

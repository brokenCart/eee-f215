// tb.v -- Testbench for Lab 3 Task 3.
// Runs det_df, det_beh, det0101_df, det0101_beh and det_moore side by side.
// The expected outputs come only from a history shift register kept in this file.
`timescale 1ns/1ps
module tb;
  reg clk = 0, rst_n = 0, x = 1;
  wire y_df, y_beh, y_0101_df, y_0101_beh, y_moore;

  det_df      U_DF       (.clk(clk), .rst_n(rst_n), .x(x), .y(y_df));
  det_beh     U_BEH      (.clk(clk), .rst_n(rst_n), .x(x), .y(y_beh));
  det0101_df  U_0101_DF  (.clk(clk), .rst_n(rst_n), .x(x), .y(y_0101_df));
  det0101_beh U_0101_BEH (.clk(clk), .rst_n(rst_n), .x(x), .y(y_0101_beh));
  det_moore   U_MOORE    (.clk(clk), .rst_n(rst_n), .x(x), .y(y_moore));

  string vcd_file;
  initial begin
    if ($value$plusargs("vcd=%s", vcd_file)) begin
      $dumpfile(vcd_file);
      $dumpvars(0, tb);
    end
  end

  always #5 clk = ~clk;       // 10 ns period, rising edges at 5, 15, 25, ...

  // Sent MSB first: marker right after reset, overlapping markers, near misses
  // (0111, 0100, 010), overlapping 0101, then a mix.
  parameter N = 60;
  reg [N-1:0] stream = 60'b0110_110_0111_0100_010_11_0101_01_1111_0110_0_0101_111_0110100101100_0010;
  reg [3:0] hist = 4'b1111;   // all ones: no prefix of either marker
  reg [3:0] w;
  reg exp_0110, exp_0101, exp_moore;
  integer n;
  integer err_df = 0, err_beh = 0, err_0101_df = 0, err_0101_beh = 0, err_moore = 0;
  integer count_0110 = 0, count_0101 = 0;

  initial begin
    #12 rst_n = 1;
    for (n = 0; n < N; n = n + 1) begin
      @(negedge clk) x = stream[N-1-n];
      #2;                     // let the combinational outputs follow x
      w = {hist[2:0], x};
      exp_0110  = (w == 4'b0110);
      exp_0101  = (w == 4'b0101);
      exp_moore = (hist == 4'b0110);   // the marker finished in the previous cycle
      if (exp_0110) count_0110 = count_0110 + 1;
      if (exp_0101) count_0101 = count_0101 + 1;

      if (y_df       !== exp_0110)  begin err_df       = err_df + 1;       $display("bit %0d: det_df y=%b expected %b", n, y_df, exp_0110); end
      if (y_beh      !== exp_0110)  begin err_beh      = err_beh + 1;      $display("bit %0d: det_beh y=%b expected %b", n, y_beh, exp_0110); end
      if (y_0101_df  !== exp_0101)  begin err_0101_df  = err_0101_df + 1;  $display("bit %0d: det0101_df y=%b expected %b", n, y_0101_df, exp_0101); end
      if (y_0101_beh !== exp_0101)  begin err_0101_beh = err_0101_beh + 1; $display("bit %0d: det0101_beh y=%b expected %b", n, y_0101_beh, exp_0101); end
      if (y_moore    !== exp_moore) begin err_moore    = err_moore + 1;    $display("bit %0d: det_moore y=%b expected %b", n, y_moore, exp_moore); end

      @(posedge clk) hist = w;
    end
    $display("%0d bits sent: %0d x 0110, %0d x 0101", N, count_0110, count_0101);
    $display("mismatches: det_df=%0d det_beh=%0d det0101_df=%0d det0101_beh=%0d det_moore=%0d",
             err_df, err_beh, err_0101_df, err_0101_beh, err_moore);
    if (err_df + err_beh + err_0101_df + err_0101_beh + err_moore == 0)
      $display("ALL_DET_TESTS_PASSED");
    else
      $display("DET_TESTS_FAILED");
    $finish;
  end
endmodule

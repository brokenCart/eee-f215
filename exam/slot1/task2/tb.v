// tb.v -- Part B1: complete this self-checking testbench for room_counter.
// Keep the instance name dut. Do not change model.v.
// It must end by printing one line: RESULT: PASS or RESULT: FAIL
`timescale 1ns/1ps
module tb;
  reg        clk = 0, rst_n = 0, enter = 0, leave = 0, clear = 0;
  wire [3:0] n;
  wire       full;
  room_counter dut (.clk(clk), .rst_n(rst_n), .enter(enter), .leave(leave),
                    .clear(clear), .n(n), .full(full));

  always #5 clk = ~clk;

  // (a) TODO: instantiate room_model (in model.v) as the reference model,
  //     driven by the same inputs as dut.
  wire [3:0] exp_n;
  wire exp_full;
  room_model model (.clk(clk), .rst_n(rst_n), .enter(enter), .leave(leave), .clear(clear), .n(exp_n), .full(exp_full));

  // (a) TODO: after every clock edge, compare n and full of dut with the
  //     model's outputs; on a mismatch add 1 to errors ($display helps debug).
  integer errors = 0;
  always @(posedge clk) begin
    #1;
    if (exp_full !== full || exp_n !== n) begin
      errors = errors + 1;
      $display("[t=%0d] expected: n=%0d, full=%0b | actual: n=%0d, full=%0b", $time, exp_n, exp_full, n, full);
    end
  end

  // initial begin
  //   $monitor("[t=%0d] clk=%0b rst_n=%0b enter=%0b leave=%0b clear=%0b n=%0d full=%0b", $time, clk, rst_n, enter, leave, clear, n, full);
  // end

  // (b) TODO: test cases. Change inputs only at falling clock edges.
  //     Cover every rule in the specification.
  initial begin
    #12 rst_n = 1;
    @(negedge clk) enter = 1;
    @(negedge clk) enter = 0;
    
    // enter upto 10 members
    repeat (9) @(negedge clk) {enter, leave, clear, rst_n} = 4'b1001;

    // leave members
    @(negedge clk) {enter, leave, clear, rst_n} = 4'b0000;
    @(negedge clk) {enter, leave, clear, rst_n} = 4'b0001;
    repeat (3) @(negedge clk) {enter, leave, clear, rst_n} = 4'b1001;
    @(negedge clk) {enter, leave, clear, rst_n} = 4'b0001;
    repeat (2) @(negedge clk) {enter, leave, clear, rst_n} = 4'b0101;

    // leave upto 0 members
    @(negedge clk) {enter, leave, clear, rst_n} = 4'b0000;
    @(negedge clk) {enter, leave, clear, rst_n} = 4'b0001;
    repeat (5) @(negedge clk) {enter, leave, clear, rst_n} = 4'b0101;

    // clear members
    @(negedge clk) {enter, leave, clear, rst_n} = 4'b0000;
    repeat (3) @(negedge clk) {enter, leave, clear, rst_n} = 4'b1001;
    @(negedge clk) {enter, leave, clear, rst_n} = 4'b0011;

    // clear members and enter member in the same cycle
    @(negedge clk) {enter, leave, clear, rst_n} = 4'b0000;
    repeat (3) @(negedge clk) {enter, leave, clear, rst_n} = 4'b1001;
    @(negedge clk) {enter, leave, clear, rst_n} = 4'b1011;

    // asynchronous reset active-low
    @(negedge clk) {enter, leave, clear, rst_n} = 4'b0000;
    repeat (3) @(negedge clk) {enter, leave, clear, rst_n} = 4'b1001;
    @(negedge clk) {enter, leave, clear, rst_n} = 4'b0001;
    #1 rst_n = 0; #2 rst_n = 1;
    @(negedge clk) {enter, leave, clear, rst_n} = 4'b0001;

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

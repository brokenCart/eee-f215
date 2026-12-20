// Part A: write module tank_system here.
module tank_system (input [5:0] sens, input clk, rst_n, output pump, buzz, output [1:0] led, output fault);
    wire [1:0] up;
    wire e_up, e_low;
    wire [2:0] low;
    
    level_enc U1 (.l(sens[0]), .m(sens[1]), .h(sens[2]), .q1(up[1]), .q0(up[0]), .e(e_up));
    level_enc U2 (.l(sens[3]), .m(sens[4]), .h(sens[5]), .q1(low[1]), .q0(low[0]), .e(e_low));
    or g1 (fault, e_up, e_low);
    pump_ctrl U3 (.clk(clk), .rst_n(rst_n), .up(up), .low(low), .fault(fault), .pump(pump), .buzz(buzz), .led(led));
endmodule
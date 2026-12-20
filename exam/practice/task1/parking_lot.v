// Part A: write module parking_lot here.
module parking_lot (
    input [5:0] sens,
    input       clk,
    input       rst_n,
    output [2:0] count,
    output      open_in,
    output [1:0] light,
    output      fault
);
    wire f_in, car_in, f_out, car_out;
    sensor_vote U1 (.a(sens[0]), .b(sens[1]), .c(sens[2]), .f(f_in),  .m(car_in));
    sensor_vote U2 (.a(sens[3]), .b(sens[4]), .c(sens[5]), .f(f_out), .m(car_out));
    or g1 (fault, f_in, f_out);
    occupancy_ctrl U3 (.clk(clk), .rst_n(rst_n), .car_in(car_in), .fault(fault), .car_out(car_out), .count(count), .open_in(open_in), .light(light));
endmodule
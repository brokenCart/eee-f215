// Part A: write module occupancy_ctrl here.
module occupancy_ctrl (
    input clk, rst_n, car_in, fault, car_out,
    output reg [2:0] count,
    output reg open_in,
    output reg [1:0] light
);
    always @(posedge clk or negedge rst_n) begin
        if (rst_n == 0)
            count <= 0;
        else begin
            if (car_in == 1 && car_out == 0 && count < 5)
                count <= count + 1;
            else if (car_in == 0 && car_out == 1 && count > 0)
                count <= count - 1;
        end
    end

    always @(*) begin
        open_in = car_in && (count < 5);

        if (fault)
            light = 2'b11;
        else begin
            case (count)
                3'd5: light = 2'b10;
                3'd4: light = 2'b01;
                default: light = 2'b00;
            endcase
        end
    end
endmodule
// Part A: write module pump_ctrl here.
module pump_ctrl (input clk, rst_n, input [1:0] up, input [1:0] low, input fault, output reg pump, buzz, output reg [1:0] led);
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            pump <= 0;
        else begin
            if (fault == 1 || up == 3 || low == 0)
                pump <= 0;
            else if (up == 0)
                pump <= 1;
        end
    end

    always @(*) begin
        if (fault == 1)
            led = 2'b11;
        else begin
            if (low == 0)
                led = 2'b10;
            else if (up == 3 && low != 0)
                led = 2'b01;
            else
                led = 2'b00;
        end
    end

    assign buzz = (low == 1) && (pump == 1);
endmodule
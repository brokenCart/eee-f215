// Part B3 (challenge): write module pump_guard here.
module pump_guard (input clk, rst_n, input [1:0] up, low, input fault, output reg pump, output reg stuck);
    reg [1:0] level;
    reg [2:0] count;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            pump <= 0;
            stuck <= 0;
        end
        else begin
            if (fault == 1 || up == 3 || low == 0 || stuck == 1)
                pump <= 0;
            else if (pump == 1) begin
                if (up > level) begin
                    level <= up;
                    count <= 0;
                end
                else begin
                    count = count + 1;
                    if (count >= 4) begin
                        pump <= 0;
                        stuck <= 1;
                    end
                end
            end
            else if (up == 0) begin
                pump <= 1;
                level <= up;
                count <= 0;
            end
        end
    end
endmodule
module uart_tx #(parameter CLKS_PER_BIT = 87) (
    input wire clk,
    input wire rst,
    input wire [7:0] data_in,
    input wire start,
    output reg tx,
    output reg busy
);
    // States: IDLE, START, DATA, STOP
    localparam IDLE = 2'b00, START = 2'b01, DATA = 2'b10, STOP = 2'b11;
    reg [1:0] state;
    reg [3:0] bit_index;
    reg [15:0] clk_count;
    reg [7:0] shadow_data;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= IDLE;
            tx <= 1'b1;
            busy <= 1'b0;
            clk_count <= 0;
            bit_index <= 0;
        end else begin
            case (state)
                IDLE: begin
                    tx <= 1'b1;
                    busy <= 1'b0;
                    if (start) begin
                        shadow_data <= data_in;
                        state <= START;
clk_count <= 0;
busy <= 1'b1;
                    end
                end
                START: begin
                    tx <= 1'b0; // Start bit
                    if (clk_count < CLKS_PER_BIT - 1)
                        clk_count <= clk_count + 1;
                    else begin
                        clk_count <= 0;
                        state <= DATA;
                        bit_index <= 0;
                    end
                end
                DATA: begin
                    tx <= shadow_data[bit_index];
                    if (clk_count < CLKS_PER_BIT - 1)
                        clk_count <= clk_count + 1;
                    else begin
                        clk_count <= 0;
                        if (bit_index < 7)
                            bit_index <= bit_index + 1;
                        else
                            state <= STOP;
                    end
                end
                STOP: begin
                    tx <= 1'b1; // Stop bit
                    if (clk_count < CLKS_PER_BIT - 1)
                        clk_count <= clk_count + 1;
                    else begin
                        clk_count <= 0;
                        state <= IDLE;
                        busy <= 1'b0;
                    end
                end
            endcase
        end
    end
endmodule

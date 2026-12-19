module uart_rx #(parameter CLKS_PER_BIT = 87) (
    input wire clk,
    input wire rst,
    input wire rx,
    output reg [7:0] data_out,
    output reg rx_done
);
    localparam IDLE = 2'b00, START = 2'b01, DATA = 2'b10, STOP = 2'b11;
    reg [1:0] state;
    reg [3:0] bit_index;
    reg [15:0] clk_count;
    reg [7:0] rx_shift;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= IDLE;
            rx_done <= 0;
            data_out <= 0;
            clk_count <= 0;
            bit_index <= 0;
        end else begin
            rx_done <= 1'b0; // Default pulse low
            case (state)
                IDLE: begin
                    if (rx == 1'b0) begin // Detect start bit (falling edge)
                        state <= START;
                        clk_count <= 0;
                    end
                end
                START: begin
                    // Sample at the middle of the start bit (CLKS_PER_BIT / 2)
                    if (clk_count == (CLKS_PER_BIT / 2)) begin
                        if (rx == 1'b0) begin // Confirm start bit is still low
                            clk_count <= 0;
                            state <= DATA;
                            bit_index <= 0;
                        end else
                            state <= IDLE; // False start
                    end else
                        clk_count <= clk_count + 1;
                end
                DATA: begin
                    if (clk_count < CLKS_PER_BIT - 1)
                        clk_count <= clk_count + 1;
                    else begin
                        clk_count <= 0;
                        rx_shift[bit_index] <= rx; // Sample the bit into our shift register
if (bit_index < 7)
    bit_index <= bit_index + 1;
else
    state <= STOP;
                    end
                end
                STOP: begin
                    if (clk_count < CLKS_PER_BIT - 1)
                        clk_count <= clk_count + 1;
                    else begin
                        data_out <= rx_shift;
                        rx_done <= 1'b1;
                        state <= IDLE;
                    end
                end
            endcase
        end
    end
endmodule

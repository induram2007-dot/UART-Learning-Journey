module uart_tx (
    input  wire       clk, rst, baud_tick, send,
    input  wire [7:0] din,
    output reg        tx, busy
);
    localparam IDLE=0, START=1, DATA=2, STOP=3;
    reg [1:0] state;
    reg [2:0] bit_idx;
    reg [7:0] data_reg;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= IDLE; tx <= 1'b1; busy <= 1'b0; bit_idx <= 0;
        end else begin
            case (state)
                IDLE: begin
                    tx <= 1'b1;
                    if (send) begin
                        busy <= 1'b1;
                        data_reg <= din;
                        state <= START;
                    end else busy <= 1'b0;
                end
                START: if (baud_tick) begin
                    tx <= 1'b0; // Start bit
                    bit_idx <= 0;
                    state <= DATA;
                end
                DATA: if (baud_tick) begin
                    tx <= data_reg[bit_idx];
                    if (bit_idx == 7) begin
                        state <= STOP;
                    end else begin
                       bit_idx <= bit_idx + 1;
                    end
                end
                STOP: if (baud_tick) begin
                     tx <= 1'b1;        // Drive stop bit high
                    state <= IDLE; 
                end
            endcase
        end
    end
endmodule

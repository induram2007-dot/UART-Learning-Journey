//FSM Structure
module uart_tx (
    input wire clk,
    input wire rst,
    input wire send,
    input wire [7:0] din,
    output reg tx,
    output reg busy
);
    // State definitions
    localparam IDLE  = 2'b00;
    localparam START = 2'b01;
    localparam DATA  = 2'b10;
    localparam STOP  = 2'b11;

    reg [1:0] state, next_state;
    reg [2:0] bit_cnt;
    reg [7:0] shift_reg;

    // FSM sequential & datapath logic goes here...
endmodule

//Testbench Sampling Snippet (tb_uart_tx.v)
initial begin
    // wait for start bit (falling edge on tx)
    @(negedge tx);
    // sample data bits with baud period delay
    #baud_period; // center of start bit
    for (i = 0; i < 8; i = i + 1) begin
        #baud_period;
        rx_byte[i] = tx; // sample bit
    end
    #baud_period; // stop bit
    $display("Received char: %c", rx_byte);
end

//FSM & Handshaking (uart_tx.v)
always @(posedge clk or posedge rst) begin
    if (rst) begin
        state     <= IDLE;
        tx        <= 1'b1;
        busy      <= 1'b0;
        bit_cnt   <= 3'd0;
        shift_reg <= 8'd0;
    end else begin
        case (state)
            IDLE: begin
                tx   <= 1'b1;
                busy <= 1'b0;
                if (send) begin
                    shift_reg <= din;
                    busy      <= 1'b1;
                    state     <= START;
                end
            end
            START: begin
                tx    <= 1'b0; // Start bit
                state <= DATA;
            end
            DATA: begin
                tx        <= shift_reg[0];
                shift_reg <= shift_reg >> 1;
                if (bit_cnt == 3'd7) begin
                    bit_cnt <= 3'd0;
                    state   <= STOP;
                end else begin
                    bit_cnt <= bit_cnt + 1'b1;
                end
            end
            STOP: begin
                tx    <= 1'b1; // Stop bit
                state <= IDLE;
            end
        end case
    end
end

//Back-to-Back "HELLO" Testbench (tb_uart_tx.v)
reg [7:0] message [0:4];
integer idx;

initial begin
    message[0] = "H";
    message[1] = "E";
    message[2] = "L";
    message[3] = "L";
    message[4] = "O";
    
    // Wait for reset...
    @(negedge rst);
    
    for (idx = 0; idx < 5; idx = idx + 1) begin
        @(posedge clk);
        while (busy) @(posedge clk); // Handshaking check
        din  = message[idx];
        send = 1'b1;
        @(posedge clk);
        send = 1'b0;
    end
end

//module tb_uart_hello;
    reg clk = 0;
    reg rst = 1;
    reg send = 0;
    reg [7:0] din = 8'h00;
    wire tx;
    wire busy;

    // Instantiate your UART Transmitter (and baud generator if integrated)
    uart_tx uut (
        .clk(clk),
        .rst(rst),
        .send(send),
        .din(din),
        .tx(tx),
        .busy(busy)
    );

    // Clock generation (e.g., 50MHz)
    always #10 clk = ~clk;

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_uart_hello);

        // Apply reset
        #50 rst = 0;
        #50;

    // Define the task inside your initial block or module
task send_byte(input [7:0] data);
    begin
        @(posedge clk);
        while (busy) @(posedge clk); // Wait if transmitter is busy
        din  = data;
        send = 1'b1;
        @(posedge clk);
        send = 1'b0;
    end
endtask

// Use it cleanly like this:
initial begin
    #100 rst = 0; // Release reset
    #50;
    
    send_byte("H");
    send_byte("E");
    send_byte("L");
    send_byte("L");
    send_byte("O");
    
    #100000;
    $finish;
end

        #100000;
        $finish;
    end
endmodule

// Overview
This folder contains the work completed during Week 3 of my VLSI internship.

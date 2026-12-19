`timescale 1ns / 1ps

module tb_uart_loopback();
    parameter CLKS_PER_BIT = 87;
    parameter CLK_PERIOD = 10; // 100 MHz clock

    reg clk;
    reg rst;
    reg [7:0] data_in;
    reg start;
    wire tx_line;
    wire tx_busy;
    wire [7:0] data_out;
    wire rx_done;

    // Instantiate UART Transmitter
    uart_tx #(.CLKS_PER_BIT(CLKS_PER_BIT)) u_tx (
        .clk(clk),
        .rst(rst),
        .data_in(data_in),
        .start(start),
        .tx(tx_line),
        .busy(tx_busy)
    );

    // Instantiate UART Receiver (Loopback tx_line into rx)
    uart_rx #(.CLKS_PER_BIT(CLKS_PER_BIT)) u_rx (
        .clk(clk),
        .rst(rst),
        .rx(tx_line),
        .data_out(data_out),
        .rx_done(rx_done)
    );

    // Clock generation
    always #(CLK_PERIOD/2) clk = ~clk;

    initial begin
        // Setup waveform dump
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_uart_loopback);

        // Initialize signals
        clk = 0;
        rst = 1;
        start = 0;
        data_in = 8'h00;

        // Apply reset
        #50;
        rst = 0;
        #50;

        // Send a test byte (0xAB)
        data_in = 8'hAB;
        start = 1;
        #10;
        start = 0;

        // Wait for transmission and reception to complete
        @(posedge rx_done);
        #100;

        // Check if received data matches sent data
        if (data_out == 8'hAB)
            $display("TEST PASSED: Received 0x%h correctly!", data_out);
        else
            $display("TEST FAILED: Expected 0xAB, got 0x%h", data_out);

        $finish;
    end
endmodule

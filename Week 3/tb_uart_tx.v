module tb_uart_hello;
    reg clk = 0;
    reg rst = 1;
    reg send = 0;
    reg [7:0] din = 8'h00;
    wire tx;
    wire busy;
    wire baud_tick;

    baud_gen bgen (.clk(clk), .rst(rst), .baud_tick(baud_tick));
    uart_tx uut (.clk(clk), .rst(rst), .baud_tick(baud_tick), .send(send), .din(din), .tx(tx), .busy(busy));

    always #10 clk = ~clk;

    task send_byte(input [7:0] data);
        begin
            @(posedge clk);
            while (busy) @(posedge clk);
            din  = data;
            send = 1'b1;
            @(posedge clk);
            send = 1'b0;
        end
    endtask

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_uart_hello);

        #50 rst = 0; 
        #100;
        
        send_byte("H");
        send_byte("E");
        send_byte("L");
        send_byte("L");
        send_byte("O");
        
        #100000;
        $finish;
    end
endmodule

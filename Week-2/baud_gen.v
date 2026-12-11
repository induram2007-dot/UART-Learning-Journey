// The design file
module baud_gen #(
    parameter DIVISOR = 5
)(
    input clk,
    input rst,
    output reg tick
);
    reg [$clog2(DIVISOR)-1:0] count;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            count <= 0;
            tick  <= 0;
        end else if (count == DIVISOR - 1) begin
            count <= 0;
            tick  <= 1;
        end else begin
            count <= count + 1;
            tick  <= 0;
        end
    end
endmodule

// The Testbench file
`timescale 1ns/1ps

module tb_baud_gen;
    reg clk = 0;
    reg rst = 1;
    wire tick;

    // Instantiate baud generator
  baud_gen #(.DIVISOR(5)) uut (
        .clk(clk),
        .rst(rst),
        .tick(tick)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_baud_gen);

        #15 rst = 0;
        #300;
        $finish;
    end
endmodule

//To test it with 10, just updated my testbench instantiation line like this
baud_gen #(.DIVISOR(10)) uut (
    .clk(clk),
    .rst(rst),
    .tick(tick)
);
//Tested two different baud rates by changing the DIVISOR parameter (verified two separate DIVISOR settings, observing the correct proportional tick periods).

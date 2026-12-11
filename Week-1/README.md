# UART-Week-1
UART Transmitter Project

Author: INDU R
Goal: Implement a UART transmitter in Verilog.

1. UART Frame Diagram

This is how the data looks on the wire:

       IDLE   START  D0   D1   D2   D3   D4   D5   D6   D7   STOP  IDLE
Line:   1   |   0   |              DATA (LSB first)       |  1  |  1
2. Baud Rate Calculations

Formula: Divider = (System Clock Frequency / Baud Rate) - 1

For 9600 Baud (at 50 MHz):
50,000,000 / 9600 = 5208.33
Divider = 5208
For 115200 Baud (at 50 MHz):
50,000,000 / 115200 = 434.02
Divider = 434

Baud Rate Mismatch:
If the transmitter and receiver do not agree on the baud rate, the receiver will sample the line at the wrong time intervals. This causes data corruption and framing errors (where the receiver misses the expected stop bit).

3. Module Ports Plan

Inputs:
clk: System clock (50 MHz)
reset: Active high reset
tx_start: Pulse this to start sending a byte
data_in[7:0]: The byte to send
Outputs:
tx_pin: The serial output wire
busy: High when the module is currently sending data

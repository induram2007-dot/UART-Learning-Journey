## Week 4: UART Receiver & Loopback Test
- **Mid-bit Sampling**: The receiver detects the start bit's falling edge, waits for 0.5 baud periods, and then samples data right in the middle of each bit for stability.
- **Loopback Test**: Connects the transmitter (`tx`) output directly to the receiver (`rx`) input in a testbench to verify end-to-end data integrity.
### Design Details

**Baud Rate Generator:**
* Built using a parameterized counter that divides the system clock down to the target baud period. 
* Ensures precise timing synchronization between the FPGA/simulation and external devices.

**Transmitter (TX) FSM:**
* Uses a finite state machine to manage the UART packet structure: idle state, start bit, 8 data bits, and stop bit(s).
* Serializes parallel input data safely based on the baud tick.

**Receiver (RX) & Loopback Verification:**
* Employs mid-bit sampling instead of edge sampling to avoid noise, signal jitter, and timing errors. By waiting for half a bit period after the start bit, it samples right in the middle of the signal.
* Verified via a complete TX-to-RX loopback test to ensure error-free data transmission and reception.
## How to Run Simulation
iverilog -o sim uart_tx.v uart_rx.v tb_uart_loopback.v
vvp sim
gtkwave waveform.vcd
## Simulation Results
![UART Loopback Waveform](waveform.png)

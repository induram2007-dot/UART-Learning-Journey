## Week 4: UART Receiver & Loopback Test
- **Mid-bit Sampling**: The receiver detects the start bit's falling edge, waits for 0.5 baud periods, and then samples data right in the middle of each bit for stability.
- **Loopback Test**: Connects the transmitter (`tx`) output directly to the receiver (`rx`) input in a testbench to verify end-to-end data integrity.

# UART Transmitter in Verilog

## Overview
A synthesizable UART (Universal Asynchronous Receiver-Transmitter) transmitter designed in Verilog. It serializes 8-bit parallel data into a serial bitstream with start and stop bits.

## Architecture
- **Baud Rate Generator (`baud_gen.v`)**: Divides the system clock to generate the correct tick rate for baud communication.
- **UART Transmitter (`uart_tx.v`)**: A Finite State Machine (FSM) handling IDLE, START, DATA, and STOP states.
- **Testbench (`uart_tx_tb.v`)**: Self-checking testbench that applies test vectors and generates VCD waveform dumps.
## FSM States
- **IDLE**: The line is held HIGH (`1`). The transmitter waits for the `tx_start` signal to go high.
- **START**: The line is pulled LOW (`0`) for one baud tick to signal the receiver that a byte is incoming.
- **DATA**: The 8 data bits are shifted out sequentially, least significant bit (LSB) first, on each baud tick.
- **STOP**: The line returns HIGH (`1`) for one baud tick to mark the end of the data frame.
## How to Run Simulation
Make sure you have Icarus Verilog and GTKWave installed, then run:


// Overview
This folder contains the work completed during Week 3 of my VLSI internship.

# Verilog 16-bit CPU on FPGA

This project implements a custom 16-bit CPU using Verilog HDL and deploys it on the DE1-SoC FPGA board.

## Features

- 16-bit datapath
- 8 general-purpose registers
- FSM-based control unit
- ALU supporting arithmetic and logic operations
- Program Counter integration
- Load/store instructions
- Conditional branching
- Memory-mapped I/O for LED, HEX display, and switches
- Simulation with ModelSim
- FPGA deployment using Intel Quartus Prime

## Tools

- Verilog HDL
- Intel Quartus Prime
- ModelSim
- DE1-SoC FPGA Board

## Project Structure

- `lab9-simple-processor/`: basic processor implementation and simulation files
- `lab10-enhanced-processor/`: enhanced processor with PC, branching, memory access, and memory-mapped I/O
- `docs/`: project report

## Report

See `docs/Project_BUS_CPU_16bit.pdf`.
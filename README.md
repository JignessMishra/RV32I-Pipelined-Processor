# RV32I 5-Stage Pipelined Processor

A 32-bit RISC-V (RV32I) processor implemented in Verilog HDL using a classic five-stage pipelined architecture.

I had initially made this thing for eYRC 2026-27 and now I passed a few files through AI and made it work for vivado

This project explores computer architecture, digital design, RTL development, and processor microarchitecture.

## Architecture

The processor follows a five-stage pipeline:

| Stage | Name               | Description                                       |
| ----- | ------------------ | ------------------------------------------------- |
| IF    | Instruction Fetch  | Fetches instructions from instruction memory.     |
| ID    | Instruction Decode | Decodes instructions and reads register operands. |
| EX    | Execute            | Performs ALU operations and address calculations. |
| MEM   | Memory Access      | Handles data memory operations.                   |
| WB    | Write Back         | Writes results back into the register file.       |

Refer to [`architecture.pdf`](architecture.pdf) for the processor architecture diagram.

## Repository Structure

```text
RV32I-Pipelined-Processor/
├── code/                   # Verilog RTL source files
├── test/                   # Simulation testbench
├── architecture.pdf        # Architecture documentation
└── README.md

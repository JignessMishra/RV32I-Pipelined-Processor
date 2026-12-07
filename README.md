# RV32I 5-Stage Pipelined Processor

A 32-bit RISC-V (RV32I) processor implemented in Verilog HDL using a classic five-stage pipelined architecture.

I had initially made this thing for eYRC 2026-27 and now I passed a few files through AI and made it work for vivado

This project explores computer architecture, digital design, RTL development, and processor microarchitecture.

I had initially made this thing for eYRC 2026-27 and now I passed a few files through AI and made it work for vivado. Mainly ram instantiation files were parsed through AI to get the code.

It must be noted that the testbench is not my creation and was designed by eYRC organizing team and I merely parsed it through an AI to make it work for vivado.

## Architecture

The processor follows a five-stage pipeline:

| Stage | Name               | Description                                       |
| ----- | ------------------ | ------------------------------------------------- |
| IF    | Instruction Fetch  | Fetches instructions from instruction memory.     |
| ID    | Instruction Decode | Decodes instructions and reads register operands. |
| EX    | Execute            | Performs ALU operations and address calculations. |
| MEM   | Memory Access      | Handles data memory operations.                   |
| WB    | Write Back         | Writes results back into the register file.       |

Refer to [`architecture.pdf`](architecture.pdf) for the detailed processor architecture diagram.

## Design Visuals

### Top-Level Schematic
![RV32I Top-Level Schematic](images/schematic.png)

### Simulation Results
![Simulation Result](images/simulation_result.png)

### FPGA Utilization Report
![Utilization Report](images/utilization_report.png)

## Repository Structure

```text
RV32I-Pipelined-Processor/
├── code/                   # Verilog RTL source files
├── test/                   # Simulation testbench
├── architecture.pdf        # Architecture documentation
├── images/                 # Folder containing project images
│   ├── schematic.png
│   ├── simulation_result.png
│   └── utilization_report.png
└── README.md
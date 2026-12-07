# RV32I 5-Stage Pipelined Processor

A 32-bit RISC-V (RV32I) processor implemented in Verilog HDL using a classic five-stage pipelined architecture.

I had initially made this thing for eYRC 2026-27 and now I passed a few files through AI and made it work for vivado

This project explores computer architecture, digital design, RTL development, and processor microarchitecture.

## Project Background and Acknowledgement

This processor was originally developed as part of my participation in eYRC 2026-27.

The original implementation was subsequently adapted for Xilinx Vivado compatibility. AI-assisted tools were used during the adaptation of certain memory instantiation modules and simulation infrastructure.

The original testbench was provided by the eYRC organizing team. I adapted it for compatibility with Vivado XSim; the testbench itself is not my original work.

The RTL implementation and subsequent modifications are documented in this repository.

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

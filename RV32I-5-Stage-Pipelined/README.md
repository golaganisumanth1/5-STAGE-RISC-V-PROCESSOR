# 5-Stage Pipelined RV32I Processor

A 32-bit RISC-V processor written in Verilog. It implements the RV32I base instruction set with a five-stage pipeline, data forwarding, load-use hazard detection and branch/jump flushing. Every block has a self-checking testbench, and a full-CPU testbench runs a program that covers all instruction groups.

## Pipeline

- IF: fetch the instruction using the program counter
- ID: decode, read registers, generate the immediate
- EX: ALU operation and branch decision
- MEM: data memory access
- WB: write the result back to the register file

## Hazard Handling

- Data forwarding for back-to-back dependent instructions
- One-cycle stall for load-use hazards
- Flush of wrong-path instructions on taken branches and jumps

## Supported Instructions

- R-type: ADD, SUB, AND, OR, XOR, SLL, SRL, SRA, SLT, SLTU
- I-type: ADDI, ANDI, ORI, XORI, SLTI, SLTIU, SLLI, SRLI, SRAI
- Loads: LB, LH, LW, LBU, LHU
- Stores: SB, SH, SW
- Branches: BEQ, BNE, BLT, BGE, BLTU, BGEU
- Jumps: JAL, JALR
- Upper immediates: LUI, AUIPC

FENCE, ECALL, EBREAK, CSR instructions and the M extension are not implemented.

## Design Notes

- Register x0 is always zero.
- Loads sign-extend or zero-extend as required (LB/LH vs LBU/LHU).
- Misaligned loads return zero and misaligned stores are ignored.

## Repository Structure

- src: Verilog source files
- testbench: unit testbenches and the full-CPU testbench
- docs: block diagram and waveform screenshots

## Verification

Each testbench compares outputs with expected values and prints how many tests passed and failed. The full-CPU testbench loads a program, runs it, and checks registers and data memory. It covers arithmetic with dependencies, all load and store widths, load-use stalls, all six branch conditions (taken and not taken), JAL, JALR, LUI and AUIPC.

## Tools

Verilog, ModelSim, GTKWave

# 5-Stage RISC-V Processor

A 32-bit RISC-V processor designed and implemented using Verilog HDL, based on a five-stage pipelined architecture.

## Architecture

The processor follows the classic five-stage pipeline:

Stage  Description 

 IF | Instruction Fetch 
 ID | Instruction Decode 
 EX | Execute 
 MEM | Memory Access 
 WB | Write Back 

## Design Components

- Arithmetic Logic Unit (ALU)
- Register File
- Program Counter
- Instruction Memory
- Control Unit
- Immediate Generator
- Pipeline Registers
- Hazard Detection Unit
- Forwarding Unit

## Technology Stack

- **HDL: Verilog
- **Simulation: Siemens Questa / ModelSim
- **Development: Visual Studio Code
- **Version Control: Git and GitHub

## Project Objectives

- Design a modular 32-bit RISC-V processor.
- Implement a five-stage pipelined datapath.
- Handle data and control hazards.
- Implement data forwarding and pipeline control.
- Simulate and validate individual modules and the integrated processor.

## Repository Organization

The source code, testbenches, simulation files, and technical documentation are organized separately to maintain a modular and maintainable design.

## Project Focus

Computer Architecture | RTL Design | Digital Electronics | Verilog HDL | VLSI Design

# src

Verilog source files for the pipelined RV32I processor.

## Modules

- priscv_cpu: top level module
- pipelined_datapath: the five pipeline stages, pipeline registers and connections between blocks
- program_counter: holds the current PC, synchronous reset
- instruction_memory: 256-word instruction memory addressed by the PC
- register_file: 32 registers, two read ports, one write port, x0 fixed at zero
- imm_gen: builds the immediate for I, S, B, U and J formats
- control_unit: decodes the instruction into control signals and the ALU operation
- alu: arithmetic, logic, shifts and comparisons
- bdu: branch decision unit, chooses the next PC for branches, JAL and JALR
- data_memory: byte, halfword and word loads and stores with sign and zero extension
- Forwarding unit: passes results from later stages to the ALU inputs
- Hazard detection unit: stalls the pipeline on load-use hazards

## Notes

- Misaligned loads return zero and misaligned stores are ignored.
- Update the module names above to match your files.

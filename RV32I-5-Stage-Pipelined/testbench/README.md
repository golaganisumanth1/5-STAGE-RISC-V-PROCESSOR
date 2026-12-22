# testbench

Self-checking testbenches for each module and for the full processor. Each one compares outputs with expected values and prints the number of tests passed and failed.

## Unit testbenches

- alu_tb: every ALU operation, including signed shift and set-less-than
- bdu_tb: branch conditions taken and not taken, JAL, JALR, signed and unsigned compare
- instruction_memory_tb: instruction reads at consecutive addresses
- data_memory_tb: byte, halfword and word loads and stores, sign and zero extension, misaligned access
- imm_gen_tb: immediates for I, S, B, U and J formats, including negative values
- register_file_tb: reads, writes, write enable and x0 protection
- control_unit_tb: control signals and ALU operation for each instruction type
- program_counter_tb: reset, sequential update and jump values

## Full CPU testbench

priscv_cpu_tb builds a program in instruction memory, runs it, and checks registers and data memory. It covers:

- Arithmetic and logic with back-to-back dependencies
- Immediate instructions and negative values
- LUI and AUIPC
- All load and store widths
- Load-use stall and store-data forwarding
- All six branch conditions, taken and not taken, with wrong-path flush
- JAL and JALR

## Notes

- Update the testbench names above to match your files.

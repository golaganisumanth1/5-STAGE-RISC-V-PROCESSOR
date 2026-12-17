module riscv_cpu(
    input clk,
    input reset,
    output [31:0] pc,
    output [31:0] instruction
);
wire [31:0]pc_next;
wire [31:0] second;
wire [31:0] wboutput;
program_counter pc_unit(
.clk(clk),
.reset(reset),
.pc_next(pc_next),
.pc(pc)
);
instruction_memory im(
.pc(pc),
.instruction(instruction)
);
complete_datapath cd(
.clk(clk),
.second(second),
.wboutput(wboutput),
.pc(pc),
.pc_next(pc_next),
.instruction(instruction)
);
endmodule

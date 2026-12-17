
module priscv_cpu(
input clk,
input reset,
output [31:0]pc,
output [31:0]instruction
);

wire [31:0]pc_next;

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

pipelined_datapath cd(
.clk(clk),
.reset(reset),
.instruction(instruction),
.pc(pc),
.pc_next(pc_next)
);

endmodule

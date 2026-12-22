`timescale 1ns/1ps

module test_bench;

reg [6:0] opcode;
reg [31:0] instruction;

wire reg_write, alu_src, mem_read, mem_write;
wire mem_to_reg, branch, jump, jalr;
wire [2:0] imm_type;
wire [6:0] func7;
wire [2:0] func3, load;
wire [1:0] store;
wire [3:0] alu_op;
wire [1:0] alu_control;
wire [2:0] wb_sel;
integer pass = 0;
integer fail = 0;

control_unit dut(
.opcode(opcode),
.instruction(instruction),
.reg_write(reg_write),
.alu_src(alu_src),
.mem_read(mem_read),
.mem_write(mem_write),
.mem_to_reg(mem_to_reg),
.branch(branch),
.jump(jump),
.jalr(jalr),
.imm_type(imm_type),
.func7(func7),
.func3(func3),
.load(load),
.store(store),
.alu_op(alu_op),
.alu_control(alu_control),
.wb_sel(wb_sel)
);

task drive;
input [31:0] instr;
begin
instruction = instr;
opcode = instr[6:0];
#1;
end
endtask

task check_alu;
input [3:0] expected;
begin
if (alu_op === expected) begin
pass = pass + 1;
$display("PASS: instruction = %h alu_op = %b", instruction, alu_op);
end
else begin
fail = fail + 1;
$display("FAIL: instruction = %h alu_op = %b expected = %b", instruction, alu_op, expected);
end
end
endtask

// flags = {reg_write, alu_src, mem_read, mem_write, mem_to_reg, branch, jump, jalr}
task check_ctrl;
input [7:0] flags;
input [2:0] imm;
input [2:0] wb;
input [1:0] ac;
input [3:0] aluop;
begin
if ({reg_write, alu_src, mem_read, mem_write, mem_to_reg, branch, jump, jalr} === flags &&
    imm_type === imm && wb_sel === wb && alu_control === ac && alu_op === aluop) begin
pass = pass + 1;
$display("PASS: opcode = %b", opcode);
end
else begin
fail = fail + 1;
$display("FAIL: opcode = %b", opcode);
$display("  got      flags = %b imm = %b wb = %b ac = %b alu_op = %b",
 {reg_write, alu_src, mem_read, mem_write, mem_to_reg, branch, jump, jalr}, imm_type, wb_sel, alu_control, alu_op);
$display("  expected flags = %b imm = %b wb = %b ac = %b alu_op = %b", flags, imm, wb, ac, aluop);
end
end
endtask

task check_ls;
input [2:0] exp_load;
input [1:0] exp_store;
begin
if (load === exp_load && store === exp_store) begin
pass = pass + 1;
$display("PASS: instruction = %h load = %b store = %b", instruction, load, store);
end
else begin
fail = fail + 1;
$display("FAIL: instruction = %h load = %b store = %b expected = %b %b", instruction, load, store, exp_load, exp_store);
end
end
endtask

initial begin
$dumpfile("control.vcd");
$dumpvars(0, test_bench);

drive({7'b0000000,5'd2,5'd1,3'b000,5'd3,7'b0110011}); check_ctrl(8'b10000000, 3'b000, 3'b000, 2'b10, 4'b0000);  // ADD
drive({7'b0100000,5'd2,5'd1,3'b000,5'd3,7'b0110011}); check_alu(4'b0001);   // SUB
drive({7'b0000000,5'd2,5'd1,3'b111,5'd3,7'b0110011}); check_alu(4'b0010);   // AND
drive({7'b0000000,5'd2,5'd1,3'b110,5'd3,7'b0110011}); check_alu(4'b0011);   // OR
drive({7'b0000000,5'd2,5'd1,3'b100,5'd3,7'b0110011}); check_alu(4'b0100);   // XOR
drive({7'b0000001,5'd2,5'd1,3'b100,5'd3,7'b0110011}); check_alu(4'b0101);   // DIV
drive({7'b0000000,5'd2,5'd1,3'b001,5'd3,7'b0110011}); check_alu(4'b0110);   // SLL
drive({7'b0000000,5'd2,5'd1,3'b101,5'd3,7'b0110011}); check_alu(4'b0111);   // SRL
drive({7'b0100000,5'd2,5'd1,3'b101,5'd3,7'b0110011}); check_alu(4'b1001);   // SRA
drive({7'b0000000,5'd2,5'd1,3'b010,5'd3,7'b0110011}); check_alu(4'b1000);   // SLT
drive({7'b0000000,5'd2,5'd1,3'b011,5'd3,7'b0110011}); check_alu(4'b1010);   // SLTU

drive({12'd10,5'd1,3'b000,5'd3,7'b0010011}); check_ctrl(8'b11000000, 3'b000, 3'b000, 2'b10, 4'b0000);  // ADDI
drive({12'd10,5'd1,3'b010,5'd3,7'b0010011}); check_alu(4'b1000);   // SLTI
drive({12'd10,5'd1,3'b011,5'd3,7'b0010011}); check_alu(4'b1010);   // SLTIU
drive({12'd10,5'd1,3'b100,5'd3,7'b0010011}); check_alu(4'b0100);   // XORI
drive({12'd10,5'd1,3'b110,5'd3,7'b0010011}); check_alu(4'b0011);   // ORI
drive({12'd10,5'd1,3'b111,5'd3,7'b0010011}); check_alu(4'b0010);   // ANDI
drive({7'b0000000,5'd2,5'd1,3'b001,5'd3,7'b0010011}); check_alu(4'b0110);   // SLLI
drive({7'b0000000,5'd2,5'd1,3'b101,5'd3,7'b0010011}); check_alu(4'b0111);   // SRLI
drive({7'b0100000,5'd2,5'd1,3'b101,5'd3,7'b0010011}); check_alu(4'b1001);   // SRAI

drive({12'h400,5'd1,3'b000,5'd3,7'b0010011}); check_alu(4'b0000);   // ADDI with imm bit 10 set, must stay ADD not SUB
drive({7'b0100000,5'd2,5'd1,3'b001,5'd3,7'b0010011}); check_alu(4'b0000);   // illegal SLLI falls back to ADD

drive(32'h00412083); check_ctrl(8'b11101000, 3'b000, 3'b001, 2'b00, 4'b0000);   // LW
check_ls(3'b010, 2'b10);
drive(32'h00412223); check_ctrl(8'b01010000, 3'b001, 3'b000, 2'b00, 4'b0000);   // SW
check_ls(3'b010, 2'b10);
drive(32'h00208463); check_ctrl(8'b00000100, 3'b010, 3'b000, 2'b01, 4'b0001);   // BEQ
drive({20'd0,5'd1,7'b1101111}); check_ctrl(8'b10000010, 3'b100, 3'b010, 2'b00, 4'b0000);   // JAL
drive({12'd0,5'd1,3'b000,5'd1,7'b1100111}); check_ctrl(8'b10000011, 3'b000, 3'b010, 2'b00, 4'b0000);   // JALR
drive({20'h12345,5'd1,7'b0110111}); check_ctrl(8'b11000000, 3'b011, 3'b011, 2'b00, 4'b0000);   // LUI
drive({20'h12345,5'd1,7'b0010111}); check_ctrl(8'b11000000, 3'b011, 3'b100, 2'b00, 4'b0000);   // AUIPC
drive(32'h0000007F); check_ctrl(8'b00000000, 3'b000, 3'b000, 2'b00, 4'b0000);   // invalid opcode

drive({12'd4,5'd2,3'b000,5'd1,7'b0000011}); check_ls(3'b000, 2'b00);   // LB
drive({12'd6,5'd2,3'b101,5'd1,7'b0000011}); check_ls(3'b101, 2'b01);   // LHU
drive({7'd0,5'd4,5'd2,3'b000,5'd4,7'b0100011}); check_ls(3'b000, 2'b00);   // SB
drive({7'd0,5'd4,5'd2,3'b001,5'd4,7'b0100011}); check_ls(3'b001, 2'b01);   // SH

$display("Total tests = %0d, Passed = %0d, Failed = %0d", pass + fail, pass, fail);
$finish;
end

endmodule

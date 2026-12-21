`timescale 1ns/1ps

module test_bench;

reg [31:0] pc,rs1_data,rs2_data,imm;
reg jump,branch,jalr;
reg [2:0] func3;

wire [31:0] pc_next;

bdu dut(
.pc(pc),
.rs1_data(rs1_data),
.rs2_data(rs2_data),
.imm(imm),
.jump(jump),
.branch(branch),
.jalr(jalr),
.func3(func3),
.pc_next(pc_next)
);

initial begin

pc = 100;
imm = 20;
jump = 0;
branch = 0;
jalr = 0;
rs1_data = 10;
rs2_data = 10;
func3 = 0;

#10;
$display("Normal execution: PC_next = %d",pc_next);

branch = 1;
func3 = 3'b000;
#10;
$display("BEQ: PC_next = %d",pc_next);

func3 = 3'b001;
#10;
$display("BNE: PC_next = %d",pc_next);

rs1_data = 5;
rs2_data = 10;

func3 = 3'b100;
#10;
$display("BLT: PC_next = %d",pc_next);

func3 = 3'b101;
#10;
$display("BGE: PC_next = %d",pc_next);

func3 = 3'b110;
#10;
$display("BLTU: PC_next = %d",pc_next);

func3 = 3'b111;
#10;
$display("BGEU: PC_next = %d",pc_next);

branch = 0;
jump = 1;
#10;
$display("JAL: PC_next = %d",pc_next);

jump = 0;
jalr = 1;
rs1_data = 101;
imm = 20;
#10;
$display("JALR: PC_next = %d",pc_next);

$finish;

end

endmodule
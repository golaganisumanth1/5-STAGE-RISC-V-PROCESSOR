`timescale 1ns/1ps

module test_bench;

reg [31:0] pc, rs1_data, rs2_data, imm;
reg jump, branch, jalr;
reg [2:0] func3;
wire [31:0] pc_next;
integer pass = 0;
integer fail = 0;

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

task check;
input [31:0] expected;
begin
#10;
if (pc_next === expected) begin
pass = pass + 1;
$display("PASS: pc_next = %d", pc_next);
end
else begin
fail = fail + 1;
$display("FAIL: pc_next = %d expected = %d (func3 = %b branch = %b jump = %b jalr = %b)", pc_next, expected, func3, branch, jump, jalr);
end
end
endtask

initial begin
$dumpfile("bdu.vcd");
$dumpvars(0, test_bench);

pc = 100;
imm = 20;
jump = 0;
branch = 0;
jalr = 0;
rs1_data = 10;
rs2_data = 10;
func3 = 0;
check(104);                  // normal execution

branch = 1;
func3 = 3'b000; check(120);  // BEQ taken
func3 = 3'b001; check(104);  // BNE not taken

rs1_data = 5;
rs2_data = 10;
func3 = 3'b100; check(120);  // BLT taken
func3 = 3'b101; check(104);  // BGE not taken
func3 = 3'b110; check(120);  // BLTU taken
func3 = 3'b111; check(104);  // BGEU not taken

branch = 0;
jump = 1;
check(120);                  // JAL

jump = 0;
jalr = 1;
rs1_data = 101;
imm = 20;
check(120);                  // JALR, lowest bit cleared (121 becomes 120)

jalr = 0;
branch = 1;
rs1_data = 32'hFFFFFFFF;
rs2_data = 1;
func3 = 3'b100; check(120);  // BLT: -1 < 1 signed, taken
func3 = 3'b110; check(104);  // BLTU: big unsigned number, not taken

$display("Total tests = %0d, Passed = %0d, Failed = %0d", pass + fail, pass, fail);
$finish;
end

endmodule
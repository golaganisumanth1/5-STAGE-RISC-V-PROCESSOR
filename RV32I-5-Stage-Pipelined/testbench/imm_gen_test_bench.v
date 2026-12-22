`timescale 1ns/1ps

module test_bench;
reg [31:0] instruction;
reg [2:0] imm_type;
wire [31:0] imm;
integer pass = 0;
integer fail = 0;

imm_gen imm_gen_dut(
.instruction(instruction),
.imm_type(imm_type),
.imm(imm)
);

task check;
input [31:0] expected;
begin
#1;
if (imm === expected) begin
pass = pass + 1;
$display("PASS: type = %b instruction = %h imm = %h", imm_type, instruction, imm);
end
else begin
fail = fail + 1;
$display("FAIL: type = %b instruction = %h imm = %h expected = %h", imm_type, instruction, imm, expected);
end
end
endtask

initial begin
$dumpfile("imm.vcd");
$dumpvars(0, test_bench);

instruction = 32'h00A00000; imm_type = 3'b000; check(32'h0000000A);   // I-type +10
instruction = 32'hFF600000; imm_type = 3'b000; check(32'hFFFFFFF6);   // I-type -10
instruction = 32'h00000A00; imm_type = 3'b001; check(32'h00000014);   // S-type
instruction = 32'h00000800; imm_type = 3'b010; check(32'h00000010);   // B-type
instruction = 32'h12345000; imm_type = 3'b011; check(32'h12345000);   // U-type
instruction = 32'h01000000; imm_type = 3'b100; check(32'h00000010);   // J-type
instruction = 32'hFF1FF000; imm_type = 3'b100; check(32'hFFFFFFF0);   // J-type negative
instruction = 32'hFF1FF000; imm_type = 3'b101; check(32'h00000000);   // invalid type

instruction = 32'hFE000F80; imm_type = 3'b001; check(32'hFFFFFFFF);   // S-type -1
instruction = 32'h80000000; imm_type = 3'b010; check(32'hFFFFF000);   // B-type most negative
instruction = 32'h00000080; imm_type = 3'b010; check(32'h00000800);   // B-type bit 11 from inst[7]
instruction = 32'h00100000; imm_type = 3'b100; check(32'h00000800);   // J-type bit 11 from inst[20]
instruction = 32'hFFFFF000; imm_type = 3'b011; check(32'hFFFFF000);   // U-type upper bits set
instruction = 32'h80000000; imm_type = 3'b100; check(32'hFFF00000);   // J-type most negative

$display("Total tests = %0d, Passed = %0d, Failed = %0d", pass + fail, pass, fail);
$finish;
end
endmodule
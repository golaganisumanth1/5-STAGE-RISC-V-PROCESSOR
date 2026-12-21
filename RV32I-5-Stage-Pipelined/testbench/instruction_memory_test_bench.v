`timescale 1ns/1ps

module test_bench;
reg [31:0] pc;
wire [31:0] instruction;
integer pass = 0;
integer fail = 0;

instruction_memory instruction_memory_dut(
.pc(pc),
.instruction(instruction)
);

task check;
input [31:0] expected;
begin
#1;
if (instruction === expected) begin
pass = pass + 1;
$display("PASS: pc = %d instruction = %h", pc, instruction);
end
else begin
fail = fail + 1;
$display("FAIL: pc = %d instruction = %h expected = %h", pc, instruction, expected);
end
end
endtask

initial begin
$dumpfile("imem.vcd");
$dumpvars(0, test_bench);

pc = 0;  check(32'h00500093);
pc = 4;  check(32'h00A00113);
pc = 8;  check(32'h002081B3);
pc = 12; check(32'h40110233);
pc = 16; check(32'h0020F2B3);
pc = 20; check(32'h0020E333);
pc = 24; check(32'h0020C3B3);

$display("Total tests = %0d, Passed = %0d, Failed = %0d", pass + fail, pass, fail);
$finish;
end
endmodule

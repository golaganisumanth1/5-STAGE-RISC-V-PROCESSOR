`timescale 1ns/1ps

module test_bench;
reg [31:0] a, b;
reg [3:0] op;
wire [31:0] y;
integer pass = 0;
integer fail = 0;

alu alu_dut(
.a(a),
.b(b),
.op(op),
.y(y)
);

task check;
input [31:0] expected;
begin
#5;
if (y === expected) begin
pass = pass + 1;
$display("PASS: a = %d b = %d op = %b y = %d", a, b, op, y);
end
else begin
fail = fail + 1;
$display("FAIL: a = %d b = %d op = %b y = %d expected = %d", a, b, op, y, expected);
end
end
endtask

initial
begin
$dumpfile("alu.vcd");
$dumpvars(0, test_bench);

a = 10; b = 20; op = 4'b0000; check(30);    // ADD
a = 30; b = 10; op = 4'b0001; check(20);    // SUB
a = 10; b = 12; op = 4'b0010; check(8);     // AND
a = 10; b = 12; op = 4'b0011; check(14);    // OR
a = 10; b = 12; op = 4'b0100; check(6);     // XOR
a = 10; b = 2;  op = 4'b0101; check(5);     // DIV
a = 5;  b = 2;  op = 4'b0110; check(20);    // SLL
a = 20; b = 2;  op = 4'b0111; check(5);     // SRL
a = 5;  b = 10; op = 4'b1000; check(1);     // SLT
a = 5;  b = 5;  op = 4'b1000; check(0);     // SLT
a = -16; b = 2; op = 4'b1001; check(-4);    // SRA

$display("Total tests = %0d, Passed = %0d, Failed = %0d", pass + fail, pass, fail);
$finish;
end
endmodule

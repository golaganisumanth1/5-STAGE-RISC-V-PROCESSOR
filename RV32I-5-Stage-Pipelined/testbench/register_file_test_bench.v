`timescale 1ns/1ps

module test_bench;
reg [4:0] rs1, rs2, rd;
reg [31:0] write_data;
reg clk, reg_write;
wire [31:0] read_data1, read_data2;
integer pass = 0;
integer fail = 0;

register_file register_file_dut(
.rs1(rs1),
.rs2(rs2),
.rd(rd),
.clk(clk),
.reg_write(reg_write),
.write_data(write_data),
.read_data1(read_data1),
.read_data2(read_data2)
);

initial clk = 0;
always #5 clk = ~clk;

task write_reg;
input [4:0] r;
input [31:0] data;
begin
rd = r;
write_data = data;
reg_write = 1;
@(posedge clk);
#1;
reg_write = 0;
end
endtask

task check;
input [31:0] expected1;
input [31:0] expected2;
begin
#1;
if (read_data1 === expected1 && read_data2 === expected2) begin
pass = pass + 1;
$display("PASS: rs1 = %d rs2 = %d read_data1 = %h read_data2 = %h", rs1, rs2, read_data1, read_data2);
end
else begin
fail = fail + 1;
$display("FAIL: rs1 = %d rs2 = %d read_data1 = %h read_data2 = %h expected = %h %h", rs1, rs2, read_data1, read_data2, expected1, expected2);
end
end
endtask

initial begin
$dumpfile("regfile.vcd");
$dumpvars(0, test_bench);

rs1 = 0; rs2 = 0; rd = 0; write_data = 0; reg_write = 0;

write_reg(1, 10);
write_reg(2, 20);
write_reg(3, 30);

rs1 = 1; rs2 = 2; check(10, 20);
rs1 = 3; rs2 = 1; check(30, 10);

write_reg(0, 100);
rs1 = 0; rs2 = 0; check(0, 0);              // x0 stays zero

rd = 1; write_data = 55; reg_write = 0;     // write disabled
@(posedge clk); #1;
rs1 = 1; rs2 = 2; check(10, 20);

write_reg(1, 77);                           // overwrite
rs1 = 1; rs2 = 2; check(77, 20);

rs1 = 2; rs2 = 2; check(20, 20);            // same register on both ports

write_reg(31, 32'hFFFFFFFF);
rs1 = 31; rs2 = 0; check(32'hFFFFFFFF, 0);  // highest register

write_reg(5, 1);
rs1 = 5; rs2 = 5;
rd = 5; write_data = 5; reg_write = 1;
check(1, 1);                                // before the clock edge: old value, no bypass
@(posedge clk); #1;
reg_write = 0;
check(5, 5);                                // after the edge: new value

$display("Total tests = %0d, Passed = %0d, Failed = %0d", pass + fail, pass, fail);
$finish;
end
endmodule

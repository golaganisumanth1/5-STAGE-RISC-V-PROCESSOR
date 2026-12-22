`timescale 1ns/1ps

module test_bench;
reg clk, reset;
reg [31:0] pc_next;
wire [31:0] pc;
integer pass = 0;
integer fail = 0;

program_counter program_counter_dut(
.clk(clk),
.reset(reset),
.pc_next(pc_next),
.pc(pc)
);

initial clk = 0;
always #5 clk = ~clk;

task check;
input [31:0] expected;
begin
if (pc === expected) begin
pass = pass + 1;
$display("PASS: reset = %b pc_next = %h pc = %h", reset, pc_next, pc);
end
else begin
fail = fail + 1;
$display("FAIL: reset = %b pc_next = %h pc = %h expected = %h", reset, pc_next, pc, expected);
end
end
endtask

task step;
input [31:0] nxt;
input rst;
input [31:0] expected;
begin
pc_next = nxt;
reset = rst;
@(posedge clk);
#1;
check(expected);
end
endtask

initial begin
$dumpfile("pc.vcd");
$dumpvars(0, test_bench);

reset = 1; pc_next = 0;

step(4, 1, 0);                       // reset gives 0
step(4, 0, 4);                       // normal +4
step(8, 0, 8);
step(12, 0, 12);
step(100, 0, 100);                   // jump or branch target
step(100, 0, 100);                   // same value again
step(104, 0, 104);
step(32'hFFFFFFFC, 0, 32'hFFFFFFFC); // large address
step(200, 1, 0);                     // reset overrides pc_next
step(4, 0, 4);                       // restarts after reset

step(40, 0, 40);
reset = 1; #2;
check(40);                           // synchronous reset: no change before the clock edge
@(posedge clk); #1;
check(0);                            // changes at the edge
step(8, 1, 0);                       // reset held for a second cycle

$display("Total tests = %0d, Passed = %0d, Failed = %0d", pass + fail, pass, fail);
$finish;
end
endmodule

`timescale 1ns/1ps

module test_bench;

reg clk, mem_read, mem_write;
reg [2:0] load;
reg [1:0] store;
reg [31:0] address, write_data;
wire [31:0] read_data;
integer pass = 0;
integer fail = 0;

data_memory data_memory_dut(
.clk(clk),
.load(load),
.store(store),
.mem_read(mem_read),
.mem_write(mem_write),
.address(address),
.write_data(write_data),
.read_data(read_data)
);

initial clk = 0;
always #5 clk = ~clk;

task write_mem;
input [1:0] st;
input [31:0] addr;
input [31:0] data;
begin
mem_read = 0;
mem_write = 1;
store = st;
address = addr;
write_data = data;
@(posedge clk);
#1;
mem_write = 0;
end
endtask

task read_mem;
input [2:0] ld;
input [31:0] addr;
begin
mem_read = 1;
mem_write = 0;
load = ld;
address = addr;
end
endtask

task check;
input [31:0] expected;
begin
#1;
if (read_data === expected) begin
pass = pass + 1;
$display("PASS: load = %b address = %d read_data = %h", load, address, read_data);
end
else begin
fail = fail + 1;
$display("FAIL: load = %b address = %d read_data = %h expected = %h", load, address, read_data, expected);
end
end
endtask

initial begin
$dumpfile("dmem.vcd");
$dumpvars(0, test_bench);

mem_read = 0; mem_write = 0; load = 0; store = 0; address = 0; write_data = 0;

write_mem(2'b10, 4, 32'h80FF7F01);

read_mem(3'b010, 4); check(32'h80FF7F01);    // LW

read_mem(3'b000, 4); check(32'h00000001);    // LB
read_mem(3'b000, 5); check(32'h0000007F);    // LB
read_mem(3'b000, 6); check(32'hFFFFFFFF);    // LB sign extended
read_mem(3'b000, 7); check(32'hFFFFFF80);    // LB sign extended

read_mem(3'b001, 4); check(32'h00007F01);    // LH
read_mem(3'b001, 6); check(32'hFFFF80FF);    // LH sign extended

read_mem(3'b100, 4); check(32'h00000001);    // LBU
read_mem(3'b100, 5); check(32'h0000007F);    // LBU
read_mem(3'b100, 6); check(32'h000000FF);    // LBU zero extended
read_mem(3'b100, 7); check(32'h00000080);    // LBU zero extended

read_mem(3'b101, 4); check(32'h00007F01);    // LHU
read_mem(3'b101, 6); check(32'h000080FF);    // LHU zero extended

write_mem(2'b00, 4, 32'h000000AA); read_mem(3'b010, 4); check(32'h80FF7FAA);    // SB
write_mem(2'b00, 5, 32'h000000BB); read_mem(3'b010, 4); check(32'h80FFBBAA);    // SB
write_mem(2'b00, 6, 32'h000000CC); read_mem(3'b010, 4); check(32'h80CCBBAA);    // SB
write_mem(2'b00, 7, 32'h000000DD); read_mem(3'b010, 4); check(32'hDDCCBBAA);    // SB

write_mem(2'b01, 4, 32'h00001234); read_mem(3'b010, 4); check(32'hDDCC1234);    // SH
write_mem(2'b01, 6, 32'h00005678); read_mem(3'b010, 4); check(32'h56781234);    // SH

read_mem(3'b010, 5); check(32'h00000000);    // LW misaligned
read_mem(3'b001, 5); check(32'h00000000);    // LH misaligned

write_mem(2'b10, 5, 32'hFFFFFFFF); read_mem(3'b010, 4); check(32'h56781234);    // SW misaligned, no change
write_mem(2'b01, 5, 32'h0000FFFF); read_mem(3'b010, 4); check(32'h56781234);    // SH misaligned, no change

mem_read = 0; mem_write = 0; load = 3'b010; address = 4; check(32'h00000000);    // no read

$display("Total tests = %0d, Passed = %0d, Failed = %0d", pass + fail, pass, fail);
$finish;
end

endmodule

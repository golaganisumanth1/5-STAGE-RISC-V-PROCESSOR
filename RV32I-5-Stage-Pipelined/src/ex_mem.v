
module ex_mem(
input clk,reset,stall,flush,
input [31:0]pc_plus4_in,alu_result_in,read_data2_in,imm_in,pc_imm_in,
input [4:0]rd_in,
input [2:0]wb_sel_in,load_in,
input [1:0]store_in,
input reg_write_in,mem_read_in,mem_write_in,
output reg [31:0]pc_plus4_out,alu_result_out,read_data2_out,imm_out,pc_imm_out,
output reg [4:0]rd_out,
output reg [2:0]wb_sel_out,load_out,
output reg [1:0]store_out,
output reg reg_write_out,mem_read_out,mem_write_out
);

always @(posedge clk)
begin
if(reset || flush)
begin
pc_plus4_out<=32'b0;
alu_result_out<=32'b0;
read_data2_out<=32'b0;
imm_out<=32'b0;
pc_imm_out<=32'b0;
rd_out<=5'b0;
wb_sel_out<=3'b0;
load_out<=3'b0;
store_out<=2'b0;
reg_write_out<=1'b0;
mem_read_out<=1'b0;
mem_write_out<=1'b0;
end
else if(!stall)
begin
pc_plus4_out<=pc_plus4_in;
alu_result_out<=alu_result_in;
read_data2_out<=read_data2_in;
imm_out<=imm_in;
pc_imm_out<=pc_imm_in;
rd_out<=rd_in;
wb_sel_out<=wb_sel_in;
load_out<=load_in;
store_out<=store_in;
reg_write_out<=reg_write_in;
mem_read_out<=mem_read_in;
mem_write_out<=mem_write_in;
end
end

endmodule



module id_ex(
input clk,reset,stall,flush,
input [31:0]pc_in,pc_plus4_in,read_data1_in,read_data2_in,imm_in,
input [4:0]rs1_in,rs2_in,rd_in,
input [3:0]alu_op_in,
input [2:0]wb_sel_in,load_in,func3_in,
input [1:0]store_in,
input alu_src_in,reg_write_in,mem_read_in,mem_write_in,branch_in,jump_in,jalr_in,
output reg [31:0]pc_out,pc_plus4_out,read_data1_out,read_data2_out,imm_out,
output reg [4:0]rs1_out,rs2_out,rd_out,
output reg [3:0]alu_op_out,
output reg [2:0]wb_sel_out,load_out,func3_out,
output reg [1:0]store_out,
output reg alu_src_out,reg_write_out,mem_read_out,mem_write_out,branch_out,jump_out,jalr_out
);

always @(posedge clk)
begin
if(reset || flush)
begin
pc_out<=32'b0;
pc_plus4_out<=32'b0;
read_data1_out<=32'b0;
read_data2_out<=32'b0;
imm_out<=32'b0;
rs1_out<=5'b0;
rs2_out<=5'b0;
rd_out<=5'b0;
alu_op_out<=4'b0;
wb_sel_out<=3'b0;
load_out<=3'b0;
func3_out<=3'b0;
store_out<=2'b0;
alu_src_out<=1'b0;
reg_write_out<=1'b0;
mem_read_out<=1'b0;
mem_write_out<=1'b0;
branch_out<=1'b0;
jump_out<=1'b0;
jalr_out<=1'b0;
end
else if(!stall)
begin
pc_out<=pc_in;
pc_plus4_out<=pc_plus4_in;
read_data1_out<=read_data1_in;
read_data2_out<=read_data2_in;
imm_out<=imm_in;
rs1_out<=rs1_in;
rs2_out<=rs2_in;
rd_out<=rd_in;
alu_op_out<=alu_op_in;
wb_sel_out<=wb_sel_in;
load_out<=load_in;
func3_out<=func3_in;
store_out<=store_in;
alu_src_out<=alu_src_in;
reg_write_out<=reg_write_in;
mem_read_out<=mem_read_in;
mem_write_out<=mem_write_in;
branch_out<=branch_in;
jump_out<=jump_in;
jalr_out<=jalr_in;
end
end

endmodule


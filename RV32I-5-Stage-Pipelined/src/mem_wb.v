
module mem_wb(
input clk,reset,stall,flush,
input [31:0]alu_result_in,mem_data_in,pc_plus4_in,imm_in,pc_imm_in,
input [4:0]rd_in,
input [2:0]wb_sel_in,
input reg_write_in,
output reg [31:0]alu_result_out,mem_data_out,pc_plus4_out,imm_out,pc_imm_out,
output reg [4:0]rd_out,
output reg [2:0]wb_sel_out,
output reg reg_write_out
);

always @(posedge clk)
begin
if(reset || flush)
begin
alu_result_out<=32'b0;
mem_data_out<=32'b0;
pc_plus4_out<=32'b0;
imm_out<=32'b0;
pc_imm_out<=32'b0;
rd_out<=5'b0;
wb_sel_out<=3'b0;
reg_write_out<=1'b0;
end
else if(!stall)
begin
alu_result_out<=alu_result_in;
mem_data_out<=mem_data_in;
pc_plus4_out<=pc_plus4_in;
imm_out<=imm_in;
pc_imm_out<=pc_imm_in;
rd_out<=rd_in;
wb_sel_out<=wb_sel_in;
reg_write_out<=reg_write_in;
end
end

endmodule


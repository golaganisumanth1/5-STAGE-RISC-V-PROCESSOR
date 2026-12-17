module forwarding_unit(
input [4:0]rs1_ex,rs2_ex,rd_mem,rd_wb,
input reg_write_mem,reg_write_wb,mem_read_mem,
output reg [1:0]forward_a,forward_b
);
always @(*)
begin
forward_a=2'b00;
forward_b=2'b00;
if(reg_write_mem && !mem_read_mem && rd_mem!=0 && rd_mem==rs1_ex)
forward_a=2'b10;
else if(reg_write_wb && rd_wb!=0 && rd_wb==rs1_ex)
forward_a=2'b01;
if(reg_write_mem && !mem_read_mem && rd_mem!=0 && rd_mem==rs2_ex)
forward_b=2'b10;
else if(reg_write_wb && rd_wb!=0 && rd_wb==rs2_ex)
forward_b=2'b01;
end
endmodule
module hazard_detection_unit(
input mem_read_ex,
input [4:0]rd_ex,
input [31:0]instruction_id,
output reg stall
);
reg uses_rs1,uses_rs2;
always @(*)
begin
uses_rs1=0;
uses_rs2=0;
case(instruction_id[6:0])
7'b0110011: begin uses_rs1=1; uses_rs2=1; end
7'b0010011,7'b0000011,7'b1100111: uses_rs1=1;
7'b0100011,7'b1100011: begin uses_rs1=1; uses_rs2=1; end
default: begin uses_rs1=0; uses_rs2=0; end
endcase
stall=0;
if(mem_read_ex && rd_ex!=0)
if((uses_rs1 && rd_ex==instruction_id[19:15]) ||
   (uses_rs2 && rd_ex==instruction_id[24:20]))
stall=1;
end
endmodule
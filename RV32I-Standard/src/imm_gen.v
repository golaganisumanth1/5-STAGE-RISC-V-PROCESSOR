module imm_gen(
input [31:0] instruction,
input [2:0]imm_type,
output reg[31:0] imm
);
always@(*)
begin 
case(imm_type)
4'b0000: imm = {{20{instruction[31]}}, instruction[31:20]};
4'b0001: imm = {{20{instruction[31]}},instruction[31:25],instruction[11:7]};
4'b0010: imm = {{20{instruction[31]}},instruction[7],instruction[30:25],instruction[11:8],1'b0};
4'b0011: imm = {instruction[31:12],12'b0};
4'b0100: imm ={{12{instruction[31]}}, instruction[19:12], instruction[20], instruction[30:21], 1'b0};
default : imm = 32'b0;
endcase 
end 
endmodule

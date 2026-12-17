module if_id(
input [31:0] pc_in,pc_plus4_in,instruction_in,
input reset,stall,flush,clk,
output reg [31:0]pc_out,pc_plus4_out,instruction_out
);
always@(posedge clk)
begin
if(reset)
    begin
        pc_out <= 32'b0;
        pc_plus4_out <= 32'b0;
        instruction_out <= 32'h00000013;
    end
else if(flush)
    begin
        pc_out <= 32'b0;
        pc_plus4_out <= 32'b0;
        instruction_out <= 32'h00000013;
    end
else if(!stall)
    begin
        pc_out <= pc_in;
        pc_plus4_out <= pc_plus4_in;
        instruction_out <= instruction_in;
    end
end

endmodule

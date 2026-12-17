module instruction_memory(
input [31:0] pc,
output reg[31:0] instruction
);
reg [31:0] memory [0:255];
initial begin
    memory[0] = 32'h00500093; 
    memory[1] = 32'h00A00113; 
    memory[2] = 32'h002081B3; 
    memory[3] = 32'h40110233;
    memory[4] = 32'h0020F2B3; 
    memory[5] = 32'h0020E333; 
    memory[6] = 32'h0020C3B3; 
end
always @(*)
begin 
instruction = memory[pc/4];
end
endmodule

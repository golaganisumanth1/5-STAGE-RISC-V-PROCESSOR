module bdu(
input [31:0]pc,rs1_data,rs2_data,
input [31:0]imm,
input jump,branch,jalr,
input[2:0]func3,
output reg [31:0]pc_next,
output reg branch_taken
);

always@(*)
begin
pc_next = pc + 4;
branch_taken = 1'b0;

if(jalr)
begin
    pc_next = (rs1_data + imm) & 32'hFFFFFFFE;
    branch_taken = 1'b1;
end

else if(jump)
begin
    pc_next = pc + imm;
    branch_taken = 1'b1;
end

else if(branch)
begin
    case(func3)

    3'b000:
    begin
        if(rs1_data==rs2_data)
            branch_taken = 1'b1;
    end

    3'b001:
    begin
        if(rs1_data!=rs2_data)
            branch_taken = 1'b1;
    end

    3'b100:
    begin
        if($signed(rs1_data)<$signed(rs2_data))
            branch_taken = 1'b1;
    end

    3'b101:
    begin
        if($signed(rs1_data)>=$signed(rs2_data))
            branch_taken = 1'b1;
    end

    3'b110:
    begin
        if(rs1_data<rs2_data)
            branch_taken = 1'b1;
    end

    3'b111:
    begin
        if(rs1_data>=rs2_data)
            branch_taken = 1'b1;
    end

    default:
        branch_taken = 1'b0;

    endcase

    if(branch_taken)
        pc_next = pc + imm;
end

end
endmodule

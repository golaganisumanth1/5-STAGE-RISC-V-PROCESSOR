module control_unit(
input [6:0] opcode,
input [31:0] instruction,
output reg reg_write,alu_src,mem_read,mem_write,mem_to_reg,branch,jump,jalr,
output reg [2:0] imm_type,
output wire [6:0] func7,
output wire [2:0] func3,load,
output wire [1:0] store,
output reg [3:0] alu_op,
output reg [1:0] alu_control,
output reg [2:0] wb_sel
);

assign func3 = instruction[14:12];
assign func7 = instruction[31:25];
assign load = func3;
assign store = func3[1:0];
always @(*)
begin

reg_write = 0;
alu_src = 0;
mem_read = 0;
mem_write = 0;
mem_to_reg = 0;
branch = 0;
jump = 0;
jalr = 0;
imm_type = 3'b000;
alu_control = 2'b00;
wb_sel = 3'b000;
case(opcode)

7'b0110011:
begin
    reg_write = 1;
    alu_control = 2'b10;
wb_sel = 3'b000;
end

7'b0010011:
begin
    reg_write = 1;
    alu_src = 1;
    alu_control = 2'b10;
wb_sel = 3'b000;
end

7'b0000011:
begin
    reg_write = 1;
    alu_src = 1;
    mem_read = 1;
    mem_to_reg = 1;
imm_type = 3'b000;
wb_sel = 3'b001;
end

7'b0100011:
begin
    alu_src = 1;
    mem_write = 1;
    imm_type = 3'b001;

end

7'b1100011:
begin
    branch = 1;
    imm_type = 3'b010;
    alu_control = 2'b01;
end

7'b1101111:
begin
    reg_write = 1;
    jump = 1;
    imm_type = 3'b100;
wb_sel = 3'b010;
end

7'b1100111:
begin
    reg_write = 1;
    jump = 1;
    jalr = 1;
    imm_type = 3'b000;
wb_sel = 3'b010;
end

7'b0110111:
begin
    reg_write = 1;
    alu_src = 1;
    imm_type = 3'b011;
wb_sel = 3'b011;
end

7'b0010111:
begin
    reg_write = 1;
    alu_src = 1;
    imm_type = 3'b011;
 wb_sel = 3'b100;
end

default:
begin
    reg_write = 0;
    alu_src = 0;
    mem_read = 0;
    mem_write = 0;
    mem_to_reg = 0;
    branch = 0;
    jump = 0;
    jalr = 0;
    imm_type = 3'b000;
    alu_control = 2'b00;
wb_sel = 3'b000;
end

endcase
end


always @(*)
begin

alu_op = 4'b0000;

case(alu_control)

2'b00:
    alu_op = 4'b0000;

2'b01:
    alu_op = 4'b0001;

2'b10:
begin

    case(opcode)

    7'b0110011:
    begin
        case({func7,func3})

        10'b0000000000: alu_op = 4'b0000;
        10'b0100000000: alu_op = 4'b0001;
        10'b0000000111: alu_op = 4'b0010;
        10'b0000000110: alu_op = 4'b0011;
        10'b0000000100: alu_op = 4'b0100;
        10'b0000000001: alu_op = 4'b0110;
        10'b0000000101: alu_op = 4'b0111;
        10'b0100000101: alu_op = 4'b1001;
        10'b0000000010: alu_op = 4'b1000;
        10'b0000000011: alu_op = 4'b1010;
        10'b0000001100: alu_op = 4'b0101;   
        default: alu_op = 4'b0000;

        endcase
    end

    7'b0010011:
    begin
        case(func3)

        3'b000: alu_op = 4'b0000;
        3'b010: alu_op = 4'b1000;
        3'b011: alu_op = 4'b1010;
        3'b100: alu_op = 4'b0100;
        3'b110: alu_op = 4'b0011;
        3'b111: alu_op = 4'b0010;

        3'b001:
        begin
            if(func7 == 7'b0000000)
                alu_op = 4'b0110;
            else
                alu_op = 4'b0000;
        end

        3'b101:
        begin
            if(func7 == 7'b0000000)
                alu_op = 4'b0111;
            else if(func7 == 7'b0100000)
                alu_op = 4'b1001;
            else
                alu_op = 4'b0000;
        end

        default: alu_op = 4'b0000;

        endcase
    end

    default: alu_op = 4'b0000;

    endcase
end

default:
    alu_op = 4'b0000;

endcase
end

endmodule

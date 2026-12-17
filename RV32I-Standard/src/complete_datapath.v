module complete_datapath(
input clk,
input [31:0] instruction,pc,
output [31:0] second,pc_next,
output reg [31:0] wboutput
);

wire reg_write,alu_src,mem_read,mem_write,mem_to_reg,branch,jump;
wire [2:0] imm_type,func3,load;
wire [6:0] func7;
wire [3:0] alu_op;
wire [1:0] alu_control,store;
wire [31:0] pcr,luir,auipcr;
wire [31:0] bdu_r;
wire jalr;
wire [2:0] wb_sel;
wire [31:0]  data_mem_r,rs1_data,rs2_data,imm,alu_r;

control_unit cu(
.opcode(instruction[6:0]),
.instruction(instruction),
.reg_write(reg_write),
.wb_sel(wb_sel),
.alu_src(alu_src),
.mem_read(mem_read),
.mem_write(mem_write),
.mem_to_reg(mem_to_reg),
.branch(branch),
.jump(jump),
.jalr(jalr),
.imm_type(imm_type),
.func7(func7),
.func3(func3),
.load(load),
.store(store),
.alu_op(alu_op),
.alu_control(alu_control)
);

register_file rf(
.rs1(instruction[19:15]),
.rs2(instruction[24:20]),
.rd(instruction[11:7]),
.write_data(wboutput),
.reg_write(reg_write),
.clk(clk),
.read_data1(rs1_data),
.read_data2(rs2_data)
);

imm_gen ig(
.instruction(instruction),
.imm_type(imm_type),
.imm(imm)
);

assign second = alu_src ? imm : rs2_data;

alu alu_unit(
.a(rs1_data),
.b(second),
.op(alu_op),
.y(alu_r)
);

data_memory dm(
    .clk(clk),
    .load(load),
    .store(store),
    .mem_read(mem_read),
    .mem_write(mem_write),
    .address(alu_r),
    .write_data(rs2_data),
    .read_data(data_mem_r)
);

bdu bdu_unit(
    .pc(pc),
    .rs1_data(rs1_data),
    .rs2_data(rs2_data),
    .imm(imm),
    .jump(jump),
    .branch(branch),
    .jalr(jalr),
    .func3(func3),
    .pc_next(bdu_r)
);

assign pcr = pc + 4;
assign luir = imm;
assign auipcr = pc + imm;
assign pc_next = bdu_r;


always @(*)
begin
    case(wb_sel)
    3'b000: wboutput = alu_r;
    3'b001: wboutput = data_mem_r;
    3'b010: wboutput = pcr;
    3'b011: wboutput = luir;
    3'b100: wboutput = auipcr;
    default: wboutput = 32'b0;
    endcase
end

endmodule


module pipelined_datapath(
input clk,reset,
input [31:0]instruction,pc,
output [31:0]pc_next
);

wire [31:0]if_pc,if_pc4,if_instruction;
wire [31:0]id_pc,id_pc4,id_rs1_data,id_rs2_data,id_imm;
wire [4:0]id_rs1,id_rs2,id_rd;
wire [3:0]id_alu_op;
wire [2:0]id_wb_sel,id_load,id_func3;
wire [1:0]id_store;
wire id_alu_src,id_reg_write,id_mem_read,id_mem_write;
wire id_branch,id_jump,id_jalr;

wire [31:0]ex_pc,ex_pc4,ex_rs1_data,ex_rs2_data,ex_imm;
wire [4:0]ex_rs1,ex_rs2,ex_rd;
wire [3:0]ex_alu_op;
wire [2:0]ex_wb_sel,ex_load,ex_func3;
wire [1:0]ex_store;
wire ex_alu_src,ex_reg_write,ex_mem_read,ex_mem_write;
wire ex_branch,ex_jump,ex_jalr;

wire [31:0]mem_pc4,mem_alu_result,mem_store_data,mem_imm,mem_pc_imm;
wire [4:0]mem_rd;
wire [2:0]mem_wb_sel,mem_load;
wire [1:0]mem_store;
wire mem_reg_write,mem_read,mem_write;

wire [31:0]wb_alu_result,wb_mem_data,wb_pc4,wb_imm,wb_pc_imm;
wire [4:0]wb_rd;
wire [2:0]wb_sel;
wire wb_reg_write;
wire [31:0]wboutput;

wire [2:0]imm_type,load;
wire [1:0]store,alu_control;
wire [3:0]alu_op;
wire [2:0]wb_sel_id,func3;
wire [6:0]func7;
wire reg_write,alu_src,mem_read_id,mem_write_id;
wire mem_to_reg,branch,jump,jalr;

wire [31:0]rs1_data,rs2_data,imm;
wire [31:0]id_read1,id_read2;
wire [31:0]forwarded_a,forwarded_b;
wire [31:0]ex_mem_forward_data;
wire [31:0]alu_a,alu_b,alu_result;
wire [31:0]mem_data,branch_target,pc_imm;

wire [1:0]forward_a,forward_b;
wire hazard_stall,branch_taken;

if_id ifid(
.clk(clk),
.reset(reset),
.stall(hazard_stall),
.flush(branch_taken),
.pc_in(pc),
.pc_plus4_in(pc+4),
.instruction_in(instruction),
.pc_out(if_pc),
.pc_plus4_out(if_pc4),
.instruction_out(if_instruction)
);

control_unit cu(
.opcode(if_instruction[6:0]),
.instruction(if_instruction),
.reg_write(reg_write),
.wb_sel(wb_sel_id),
.alu_src(alu_src),
.mem_read(mem_read_id),
.mem_write(mem_write_id),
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
.rs1(if_instruction[19:15]),
.rs2(if_instruction[24:20]),
.rd(wb_rd),
.write_data(wboutput),
.reg_write(wb_reg_write),
.clk(clk),
.read_data1(rs1_data),
.read_data2(rs2_data)
);

imm_gen ig(
.instruction(if_instruction),
.imm_type(imm_type),
.imm(imm)
);

assign id_read1=(wb_reg_write && wb_rd!=0 && wb_rd==if_instruction[19:15])?wboutput:rs1_data;
assign id_read2=(wb_reg_write && wb_rd!=0 && wb_rd==if_instruction[24:20])?wboutput:rs2_data;

id_ex idex(
.clk(clk),
.reset(reset),
.stall(1'b0),
.flush(hazard_stall || branch_taken),
.pc_in(if_pc),
.pc_plus4_in(if_pc4),
.read_data1_in(id_read1),
.read_data2_in(id_read2),
.imm_in(imm),
.rs1_in(if_instruction[19:15]),
.rs2_in(if_instruction[24:20]),
.rd_in(if_instruction[11:7]),
.alu_op_in(alu_op),
.wb_sel_in(wb_sel_id),
.load_in(load),
.func3_in(func3),
.store_in(store),
.alu_src_in(alu_src),
.reg_write_in(reg_write),
.mem_read_in(mem_read_id),
.mem_write_in(mem_write_id),
.branch_in(branch),
.jump_in(jump),
.jalr_in(jalr),
.pc_out(ex_pc),
.pc_plus4_out(ex_pc4),
.read_data1_out(ex_rs1_data),
.read_data2_out(ex_rs2_data),
.imm_out(ex_imm),
.rs1_out(ex_rs1),
.rs2_out(ex_rs2),
.rd_out(ex_rd),
.alu_op_out(ex_alu_op),
.wb_sel_out(ex_wb_sel),
.load_out(ex_load),
.func3_out(ex_func3),
.store_out(ex_store),
.alu_src_out(ex_alu_src),
.reg_write_out(ex_reg_write),
.mem_read_out(ex_mem_read),
.mem_write_out(ex_mem_write),
.branch_out(ex_branch),
.jump_out(ex_jump),
.jalr_out(ex_jalr)
);

forwarding_unit fu(
.rs1_ex(ex_rs1),
.rs2_ex(ex_rs2),
.rd_mem(mem_rd),
.rd_wb(wb_rd),
.reg_write_mem(mem_reg_write),
.reg_write_wb(wb_reg_write),
.mem_read_mem(mem_read),
.forward_a(forward_a),
.forward_b(forward_b)
);

assign ex_mem_forward_data =
(mem_wb_sel==3'b000)?mem_alu_result:
(mem_wb_sel==3'b010)?mem_pc4:
(mem_wb_sel==3'b011)?mem_imm:
(mem_wb_sel==3'b100)?mem_pc_imm:
32'b0;

assign forwarded_a =
(forward_a==2'b10)?ex_mem_forward_data:
(forward_a==2'b01)?wboutput:
ex_rs1_data;

assign forwarded_b =
(forward_b==2'b10)?ex_mem_forward_data:
(forward_b==2'b01)?wboutput:
ex_rs2_data;

assign alu_a=forwarded_a;
assign alu_b=ex_alu_src?ex_imm:forwarded_b;
assign pc_imm=ex_pc+ex_imm;

alu alu_unit(
.a(alu_a),
.b(alu_b),
.op(ex_alu_op),
.y(alu_result)
);

bdu bdu_unit(
.pc(ex_pc),
.rs1_data(forwarded_a),
.rs2_data(forwarded_b),
.imm(ex_imm),
.jump(ex_jump),
.branch(ex_branch),
.jalr(ex_jalr),
.func3(ex_func3),
.pc_next(branch_target),
.branch_taken(branch_taken)
);



hazard_detection_unit hdu(
.mem_read_ex(ex_mem_read),
.rd_ex(ex_rd),
.instruction_id(if_instruction),
.stall(hazard_stall)
);

ex_mem exmem(
.clk(clk),
.reset(reset),
.stall(1'b0),
.flush(1'b0),
.pc_plus4_in(ex_pc4),
.alu_result_in(alu_result),
.read_data2_in(forwarded_b),
.imm_in(ex_imm),
.pc_imm_in(pc_imm),
.rd_in(ex_rd),
.wb_sel_in(ex_wb_sel),
.load_in(ex_load),
.store_in(ex_store),
.reg_write_in(ex_reg_write),
.mem_read_in(ex_mem_read),
.mem_write_in(ex_mem_write),
.pc_plus4_out(mem_pc4),
.alu_result_out(mem_alu_result),
.read_data2_out(mem_store_data),
.imm_out(mem_imm),
.pc_imm_out(mem_pc_imm),
.rd_out(mem_rd),
.wb_sel_out(mem_wb_sel),
.load_out(mem_load),
.store_out(mem_store),
.reg_write_out(mem_reg_write),
.mem_read_out(mem_read),
.mem_write_out(mem_write)
);

data_memory dm(
.clk(clk),
.mem_read(mem_read),
.mem_write(mem_write),
.load(mem_load),
.store(mem_store),
.address(mem_alu_result),
.write_data(mem_store_data),
.read_data(mem_data)
);

mem_wb memwb(
.clk(clk),
.reset(reset),
.stall(1'b0),
.flush(1'b0),
.alu_result_in(mem_alu_result),
.mem_data_in(mem_data),
.pc_plus4_in(mem_pc4),
.imm_in(mem_imm),
.pc_imm_in(mem_pc_imm),
.rd_in(mem_rd),
.wb_sel_in(mem_wb_sel),
.reg_write_in(mem_reg_write),
.alu_result_out(wb_alu_result),
.mem_data_out(wb_mem_data),
.pc_plus4_out(wb_pc4),
.imm_out(wb_imm),
.pc_imm_out(wb_pc_imm),
.rd_out(wb_rd),
.wb_sel_out(wb_sel),
.reg_write_out(wb_reg_write)
);

assign wboutput =
(wb_sel==3'b000)?wb_alu_result:
(wb_sel==3'b001)?wb_mem_data:
(wb_sel==3'b010)?wb_pc4:
(wb_sel==3'b011)?wb_imm:
(wb_sel==3'b100)?wb_pc_imm:
32'b0;

assign pc_next=branch_taken?branch_target:
hazard_stall?pc:
pc+4;

endmodule


`timescale 1ns/1ps

module priscv_cpu_test_bench;

reg clk;
reg reset;
wire [31:0] pc;
wire [31:0] instruction;

integer p;
integer i;
integer errors;
integer tests;
integer stall_count;
integer forward_count;
integer branch_count;
integer jal_link_expected;
integer jalr_link_expected;
integer auipc_expected;

priscv_cpu dut(
    .clk(clk),
    .reset(reset),
    .pc(pc),
    .instruction(instruction)
);

always #5 clk = ~clk;

// ------------------------------------------------------------
// RISC-V instruction encoders
// ------------------------------------------------------------

function [31:0] enc_r;
    input [6:0] funct7;
    input [4:0] rs2;
    input [4:0] rs1;
    input [2:0] funct3;
    input [4:0] rd;
    input [6:0] opcode;
    begin
        enc_r = {funct7, rs2, rs1, funct3, rd, opcode};
    end
endfunction

function [31:0] enc_i;
    input integer imm;
    input [4:0] rs1;
    input [2:0] funct3;
    input [4:0] rd;
    input [6:0] opcode;
    begin
        enc_i = {imm[11:0], rs1, funct3, rd, opcode};
    end
endfunction

function [31:0] enc_s;
    input integer imm;
    input [4:0] rs2;
    input [4:0] rs1;
    input [2:0] funct3;
    input [6:0] opcode;
    begin
        enc_s = {imm[11:5], rs2, rs1, funct3, imm[4:0], opcode};
    end
endfunction

function [31:0] enc_b;
    input integer imm;
    input [4:0] rs2;
    input [4:0] rs1;
    input [2:0] funct3;
    begin
        enc_b = {imm[12], imm[10:5], rs2, rs1, funct3,
                 imm[4:1], imm[11], 7'b1100011};
    end
endfunction

function [31:0] enc_u;
    input integer imm20;
    input [4:0] rd;
    input [6:0] opcode;
    begin
        enc_u = {imm20[19:0], rd, opcode};
    end
endfunction

function [31:0] enc_j;
    input integer imm;
    input [4:0] rd;
    begin
        enc_j = {imm[20], imm[10:1], imm[11], imm[19:12],
                 rd, 7'b1101111};
    end
endfunction

// ------------------------------------------------------------
// Testbench helper tasks
// ------------------------------------------------------------

task put;
    input integer index;
    input [31:0] value;
    begin
        dut.im.memory[index] = value;
    end
endtask

task check_reg;
    input integer reg_number;
    input [31:0] expected;
    input [8*40-1:0] test_name;
    begin
        tests = tests + 1;
        if (dut.cd.rf.registers[reg_number] !== expected) begin
            errors = errors + 1;
            $display("FAIL: %0s | x%0d expected %h, got %h",
                     test_name, reg_number, expected,
                     dut.cd.rf.registers[reg_number]);
        end
        else begin
            $display("PASS: %0s | x%0d = %h",
                     test_name, reg_number, expected);
        end
    end
endtask

task check_mem;
    input integer word_index;
    input [31:0] expected;
    input [8*40-1:0] test_name;
    begin
        tests = tests + 1;
        if (dut.cd.dm.memory[word_index] !== expected) begin
            errors = errors + 1;
            $display("FAIL: %0s | memory[%0d] expected %h, got %h",
                     test_name, word_index, expected,
                     dut.cd.dm.memory[word_index]);
        end
        else begin
            $display("PASS: %0s | memory[%0d] = %h",
                     test_name, word_index, expected);
        end
    end
endtask

// Each branch test places an ADDI on the wrong path.
// If the branch is taken, the ADDI must be flushed.

task branch_case;
    input [2:0] funct3;
    input [4:0] rs1;
    input [4:0] rs2;
    input integer slot;
    begin
        put(p, enc_i(0, 0, 3'b000, 28, 7'b0010011));
        p = p + 1;

        put(p, enc_b(8, rs2, rs1, funct3));
        p = p + 1;

        put(p, enc_i(99, 0, 3'b000, 28, 7'b0010011));
        p = p + 1;

        put(p, enc_s(slot*4, 28, 24, 3'b010, 7'b0100011));
        p = p + 1;
    end
endtask

// Count pipeline events.

always @(posedge clk) begin
    if (!reset) begin
        if (dut.cd.hazard_stall)
            stall_count = stall_count + 1;

        if ((dut.cd.forward_a != 2'b00) ||
            (dut.cd.forward_b != 2'b00))
            forward_count = forward_count + 1;

        if (dut.cd.branch_taken)
            branch_count = branch_count + 1;
    end
end

// ------------------------------------------------------------
// Main verification sequence
// ------------------------------------------------------------

initial begin

    clk = 0;
    reset = 1;
    p = 0;
    errors = 0;
    tests = 0;
    stall_count = 0;
    forward_count = 0;
    branch_count = 0;
    jal_link_expected = 0;
    jalr_link_expected = 0;
    auipc_expected = 0;

    $display("====================================================");
    $display("       FIVE-STAGE PIPELINED RISC-V CPU TEST");
    $display("====================================================");

    // Allow instruction_memory initialization to finish.

    #1;

    // Initialize instruction memory with NOPs.

    for (i = 0; i < 256; i = i + 1)
        dut.im.memory[i] = 32'h00000013;

    // Initialize register file.

    for (i = 0; i < 32; i = i + 1)
        dut.cd.rf.registers[i] = 32'b0;

    // Initialize data memory.

    for (i = 0; i < 256; i = i + 1)
        dut.cd.dm.memory[i] = 32'b0;

    // --------------------------------------------------------
    // A. Basic arithmetic and RAW dependency tests
    // --------------------------------------------------------

    put(p, enc_i(10, 0, 3'b000, 1, 7'b0010011)); p=p+1;
    put(p, enc_i(123, 0, 3'b000, 0, 7'b0010011)); p=p+1;
    put(p, enc_i(3, 0, 3'b000, 2, 7'b0010011)); p=p+1;

    put(p, enc_r(7'b0000000, 2, 1, 3'b000, 3, 7'b0110011)); p=p+1;
    put(p, enc_r(7'b0100000, 2, 1, 3'b000, 4, 7'b0110011)); p=p+1;
    put(p, enc_r(7'b0000000, 2, 1, 3'b111, 5, 7'b0110011)); p=p+1;
    put(p, enc_r(7'b0000000, 2, 1, 3'b110, 6, 7'b0110011)); p=p+1;
    put(p, enc_r(7'b0000000, 2, 1, 3'b100, 7, 7'b0110011)); p=p+1;
    put(p, enc_r(7'b0000000, 2, 2, 3'b001, 8, 7'b0110011)); p=p+1;
    put(p, enc_r(7'b0000000, 2, 1, 3'b101, 9, 7'b0110011)); p=p+1;
    put(p, enc_r(7'b0100000, 2, 1, 3'b101, 10, 7'b0110011)); p=p+1;
    put(p, enc_r(7'b0000000, 1, 2, 3'b010, 11, 7'b0110011)); p=p+1;
    put(p, enc_r(7'b0000000, 2, 1, 3'b011, 12, 7'b0110011)); p=p+1;

    // --------------------------------------------------------
    // B. Immediate arithmetic and edge values
    // --------------------------------------------------------

    put(p, enc_i(-5, 0, 3'b000, 13, 7'b0010011)); p=p+1;
    put(p, enc_i(6, 1, 3'b111, 14, 7'b0010011)); p=p+1;
    put(p, enc_i(8, 2, 3'b110, 15, 7'b0010011)); p=p+1;
    put(p, enc_i(15, 1, 3'b100, 16, 7'b0010011)); p=p+1;
    put(p, enc_i(4, 2, 3'b010, 17, 7'b0010011)); p=p+1;
    put(p, enc_i(5, 1, 3'b011, 18, 7'b0010011)); p=p+1;
    put(p, enc_i(2, 2, 3'b001, 19, 7'b0010011)); p=p+1;
    put(p, enc_i(1, 1, 3'b101, 20, 7'b0010011)); p=p+1;
    put(p, enc_i(12'h401, 13, 3'b101, 21, 7'b0010011)); p=p+1;

    // Preserve immediate-operation results.

    put(p, enc_s(160, 14, 0, 3'b010, 7'b0100011)); p=p+1;
    put(p, enc_s(164, 15, 0, 3'b010, 7'b0100011)); p=p+1;
    put(p, enc_s(168, 16, 0, 3'b010, 7'b0100011)); p=p+1;
    put(p, enc_s(172, 17, 0, 3'b010, 7'b0100011)); p=p+1;
    put(p, enc_s(176, 18, 0, 3'b010, 7'b0100011)); p=p+1;
    put(p, enc_s(180, 19, 0, 3'b010, 7'b0100011)); p=p+1;
    put(p, enc_s(184, 20, 0, 3'b010, 7'b0100011)); p=p+1;
    put(p, enc_s(188, 21, 0, 3'b010, 7'b0100011)); p=p+1;

    // --------------------------------------------------------
    // C. U-type instructions
    // --------------------------------------------------------

    put(p, enc_u(20'h12345, 22, 7'b0110111)); p=p+1;
    put(p, enc_s(132, 22, 0, 3'b010, 7'b0100011)); p=p+1;

    auipc_expected = (p * 4) + 32'h00001000;

    put(p, enc_u(20'h00001, 23, 7'b0010111)); p=p+1;
    put(p, enc_s(128, 23, 0, 3'b010, 7'b0100011)); p=p+1;

    // --------------------------------------------------------
    // D. Data memory tests
    // --------------------------------------------------------

    put(p, enc_i(256, 0, 3'b000, 24, 7'b0010011)); p=p+1;

    put(p, enc_u(20'h12345, 25, 7'b0110111)); p=p+1;
    put(p, enc_i(16'h678, 25, 3'b000, 25, 7'b0010011)); p=p+1;

    put(p, enc_i(-128, 0, 3'b000, 26, 7'b0010011)); p=p+1;

    put(p, enc_s(0, 25, 24, 3'b010, 7'b0100011)); p=p+1;

    put(p, enc_i(3, 24, 3'b000, 27, 7'b0000011)); p=p+1;
    put(p, enc_i(1, 24, 3'b100, 28, 7'b0000011)); p=p+1;
    put(p, enc_i(0, 24, 3'b001, 29, 7'b0000011)); p=p+1;
    put(p, enc_i(2, 24, 3'b101, 30, 7'b0000011)); p=p+1;

    put(p, enc_s(1, 26, 24, 3'b000, 7'b0100011)); p=p+1;
    put(p, enc_i(1, 24, 3'b000, 17, 7'b0000011)); p=p+1;
    put(p, enc_s(136, 17, 0, 3'b010, 7'b0100011)); p=p+1;
    put(p, enc_i(1, 24, 3'b100, 18, 7'b0000011)); p=p+1;

    put(p, enc_s(4, 26, 24, 3'b001, 7'b0100011)); p=p+1;
    put(p, enc_i(4, 24, 3'b001, 19, 7'b0000011)); p=p+1;
    put(p, enc_i(4, 24, 3'b101, 20, 7'b0000011)); p=p+1;
    put(p, enc_i(0, 24, 3'b010, 21, 7'b0000011)); p=p+1;
    put(p, enc_i(1, 24, 3'b010, 22, 7'b0000011)); p=p+1;

    put(p, enc_s(8, 25, 24, 3'b001, 7'b0100011)); p=p+1;
    put(p, enc_i(8, 24, 3'b001, 23, 7'b0000011)); p=p+1;

    // --------------------------------------------------------
    // E. Load-use interlock and store-data forwarding
    // --------------------------------------------------------

    put(p, enc_i(42, 0, 3'b000, 27, 7'b0010011)); p=p+1;
    put(p, enc_s(16, 27, 24, 3'b010, 7'b0100011)); p=p+1;
    put(p, enc_i(16, 24, 3'b010, 16, 7'b0000011)); p=p+1;
    put(p, enc_r(7'b0000000, 1, 16, 3'b000, 17, 7'b0110011)); p=p+1;

    // --------------------------------------------------------
    // F. All six branch conditions, taken and not taken
    // --------------------------------------------------------

    branch_case(3'b000, 1, 1, 16);
    branch_case(3'b000, 1, 2, 17);

    branch_case(3'b001, 1, 2, 18);
    branch_case(3'b001, 1, 1, 19);

    branch_case(3'b100, 13, 1, 20);
    branch_case(3'b100, 1, 13, 21);

    branch_case(3'b101, 1, 13, 22);
    branch_case(3'b101, 13, 1, 23);

    branch_case(3'b110, 1, 13, 24);
    branch_case(3'b110, 13, 1, 25);

    branch_case(3'b111, 13, 1, 26);
    branch_case(3'b111, 1, 13, 27);

    // --------------------------------------------------------
    // G. JAL test
    // --------------------------------------------------------

    jal_link_expected = (p + 1) * 4;

    put(p, enc_j(8, 27)); p=p+1;
    put(p, enc_i(99, 0, 3'b000, 30, 7'b0010011)); p=p+1;
    put(p, enc_i(55, 0, 3'b000, 30, 7'b0010011)); p=p+1;

    // --------------------------------------------------------
    // H. JALR test
    // --------------------------------------------------------

    jalr_link_expected = (p + 2) * 4;

    put(p, enc_i((p + 3) * 4 + 1, 0, 3'b000, 29, 7'b0010011)); p=p+1;
    put(p, enc_i(0, 29, 3'b000, 28, 7'b1100111)); p=p+1;
    put(p, enc_i(99, 0, 3'b000, 30, 7'b0010011)); p=p+1;
    put(p, enc_i(77, 0, 3'b000, 30, 7'b0010011)); p=p+1;

    put(p, 32'h00000013);

    $display("Program assembled: %0d instructions", p);
    $display("Starting reset sequence...");

    repeat (2) @(posedge clk);
    #1 reset = 0;

    // Allow execution and pipeline drain.

    repeat (p + 35) @(posedge clk);
    #2;

    // --------------------------------------------------------
    // REGISTER CHECKS
    // --------------------------------------------------------

    $display("");
    $display("====================================================");
    $display("                  REGISTER CHECKS");
    $display("====================================================");

    check_reg(0,  32'd0,        "x0 hardwired zero");
    check_reg(1,  32'd10,       "ADDI base value");
    check_reg(2,  32'd3,        "ADDI second value");
    check_reg(3,  32'd13,       "R-type ADD");
    check_reg(4,  32'd7,        "R-type SUB");
    check_reg(5,  32'd2,        "R-type AND");
    check_reg(6,  32'd11,       "R-type OR");
    check_reg(7,  32'd9,        "R-type XOR");
    check_reg(8,  32'd24,       "R-type SLL");
    check_reg(9,  32'd1,        "R-type SRL");
    check_reg(10, 32'd1,        "R-type SRA positive");
    check_reg(11, 32'd1,        "R-type SLT signed");
    check_reg(12, 32'd0,        "R-type SLTU unsigned");
    check_reg(13, 32'hFFFFFFFB, "negative immediate");
    check_reg(14, 32'd2,        "ANDI");
    check_reg(15, 32'd11,       "ORI");
    check_reg(16, 32'd42,       "load result used by dependent ADD");
    check_reg(17, 32'd52,       "load-use dependent ADD result");
    check_reg(18, 32'd128,      "LBU zero extension");
    check_reg(19, 32'hFFFFFF80, "LH sign extension");
    check_reg(20, 32'd65408,    "LHU zero extension");
    check_reg(21, 32'h12348078, "LW after byte store");
    check_reg(22, 32'd0,        "unaligned LW returns zero");
    check_reg(23, 32'd22136,    "LH positive halfword");
    check_reg(24, 32'd256,      "base address register");
    check_reg(25, 32'h12345678, "LUI plus ADDI data pattern");
    check_reg(26, 32'hFFFFFF80, "negative byte and halfword source");
    check_reg(27, jal_link_expected, "JAL link address");
    check_reg(28, jalr_link_expected, "JALR link address");
    check_reg(29, (p - 1) * 4 + 1, "JALR odd target address register");
    check_reg(30, 32'd77, "JALR target executed, wrong path flushed");

    // --------------------------------------------------------
    // MEMORY CHECKS
    // --------------------------------------------------------

    $display("");
    $display("====================================================");
    $display("                   MEMORY CHECKS");
    $display("====================================================");

    check_mem(32, auipc_expected, "AUIPC result saved to memory");
    check_mem(33, 32'h12345000, "LUI result saved to memory");
    check_mem(34, 32'hFFFFFF80, "LB sign extension saved to memory");

    check_mem(40, 32'd2, "ANDI result preserved");
    check_mem(41, 32'd11, "ORI result preserved");
    check_mem(42, 32'd5, "XORI result preserved");
    check_mem(43, 32'd1, "SLTI result preserved");
    check_mem(44, 32'd0, "SLTIU result preserved");
    check_mem(45, 32'd12, "SLLI result preserved");
    check_mem(46, 32'd5, "SRLI result preserved");
    check_mem(47, 32'hFFFFFFFD, "SRAI negative result preserved");

    check_mem(64, 32'h12348078, "SW then SB byte-lane update");
    check_mem(65, 32'h0000FF80, "SH negative halfword");
    check_mem(66, 32'h00005678, "SH positive halfword");
    check_mem(68, 32'd42, "store data forwarding");

    check_mem(80, 32'd0, "BEQ taken flush");
    check_mem(81, 32'd99, "BEQ not-taken path");
    check_mem(82, 32'd0, "BNE taken flush");
    check_mem(83, 32'd99, "BNE not-taken path");
    check_mem(84, 32'd0, "BLT taken flush");
    check_mem(85, 32'd99, "BLT not-taken path");
    check_mem(86, 32'd0, "BGE taken flush");
    check_mem(87, 32'd99, "BGE not-taken path");
    check_mem(88, 32'd0, "BLTU taken flush");
    check_mem(89, 32'd99, "BLTU not-taken path");
    check_mem(90, 32'd0, "BGEU taken flush");
    check_mem(91, 32'd99, "BGEU not-taken path");

    // --------------------------------------------------------
    // PIPELINE CHECKS
    // --------------------------------------------------------

    $display("");
    $display("====================================================");
    $display("                 PIPELINE CHECKS");
    $display("====================================================");

    tests = tests + 1;

    if (stall_count > 0)
        $display("PASS: load-use stalls observed %0d times", stall_count);
    else begin
        errors = errors + 1;
        $display("FAIL: no load-use stall observed");
    end

    tests = tests + 1;

    if (forward_count > 0)
        $display("PASS: forwarding observed %0d times", forward_count);
    else begin
        errors = errors + 1;
        $display("FAIL: no forwarding observed");
    end

    tests = tests + 1;

    if (branch_count >= 8)
        $display("PASS: branch/jump redirects observed %0d times", branch_count);
    else begin
        errors = errors + 1;
        $display("FAIL: expected many branch/jump redirects, observed %0d",
                 branch_count);
    end

    tests = tests + 1;

    if (dut.cd.rf.registers[27] === jal_link_expected)
        $display("PASS: JAL link address x27 = %0d", jal_link_expected);
    else begin
        errors = errors + 1;
        $display("FAIL: JAL link expected %0d, got %0d",
                 jal_link_expected, dut.cd.rf.registers[27]);
    end

    tests = tests + 1;

    if (dut.cd.rf.registers[22] === 32'd0)
        $display("PASS: unaligned LW check register was zero");
    else begin
        errors = errors + 1;
        $display("FAIL: unaligned LW check register expected zero, got %h",
                 dut.cd.rf.registers[22]);
    end

    // --------------------------------------------------------
    // FINAL RESULT
    // --------------------------------------------------------

    $display("");
    $display("====================================================");
    $display("                  FINAL RESULT");
    $display("====================================================");

    $display("Tests executed : %0d", tests);
    $display("Tests failed   : %0d", errors);

    if (errors == 0)
        $display("ALL CHECKS PASSED");
    else
        $display("SOME CHECKS FAILED - inspect the messages above");

    // --------------------------------------------------------
    // RESET TEST
    // --------------------------------------------------------

    reset = 1;
    repeat (2) @(posedge clk);
    #1;

    tests = tests + 1;

    if (pc === 32'b0) begin
        $display("PASS: reset returns PC to zero");
    end
    else begin
        errors = errors + 1;
        $display("FAIL: reset PC expected 0, got %h", pc);
    end

    $display("Final tests executed : %0d", tests);
    $display("Final tests failed   : %0d", errors);

    if (errors == 0)
        $display("VERIFICATION TESTBENCH COMPLETED SUCCESSFULLY");
    else
        $display("VERIFICATION FOUND FAILURES");

    $finish;

end

endmodule


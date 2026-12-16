`timescale 1ns / 1ps
// -----------------------------------------------------------------------------
// rv32i_core_io : your single-cycle RV32I core (same IFU / CU / ALU / RegFile /
// control logic as r_type_top) with the instruction memory and data memory
// moved OUTSIDE so the SoC top can add ROM, RAM and memory-mapped I/O.
// -----------------------------------------------------------------------------
module rv32i_core_io(
    input  clk,
    input  reset,
    // instruction bus
    output [31:0] pc,
    input  [31:0] instr,
    // data bus
    output [31:0] dm_addr,
    output [31:0] dm_wdata,
    output [2:0]  dm_funct3,
    output        dm_lw,      // load  strobe
    output        dm_sw,      // store strobe
    input  [31:0] dm_rdata
);
    wire        write_reg, lui, auipc;
    wire [5:0]  alu_control;
    wire        beq_if, bneq_if, blt_if, bge_if, bltu_if, bgeu_if;
    wire        beq_cu, bneq_cu, blt_cu, bge_cu, bltu_cu, bgeu_cu;
    wire [31:0] pc_dpu, imm_target_w, jump_pc_w;
    wire        jal_com_w, jalr_com_w;

    instruction_fetch_unit IFU(
        .clk(clk), .reset(reset),
        .beq(beq_if), .bneq(bneq_if), .blt(blt_if), .bge(bge_if),
        .bltu(bltu_if), .bgeu(bgeu_if),
        .jal(jal_com_w), .jalr(jalr_com_w),
        .imm_addr(imm_target_w), .jump_imm(jump_pc_w),
        .pc(pc), .pc_dpu(pc_dpu)
    );

    control_unit CU(
        .reset(reset),
        .instruction_to_cu(instr),
        .write_reg(write_reg), .lw(dm_lw), .sw(dm_sw),
        .lui_c(lui), .auipc_c(auipc),
        .jal_c(jal_com_w), .jalr_c(jalr_com_w),
        .beq(beq_cu), .bneq(bneq_cu), .blt(blt_cu), .bge(bge_cu),
        .bltu(bltu_cu), .bgeu(bgeu_cu),
        .alu_control(alu_control)
    );

    data_path_unit_io DPU(
        .clk(clk), .reset(reset),
        .instruction_code(instr),
        .pc_in(pc_dpu),
        .write_reg(write_reg),
        .lw(dm_lw), .sw(dm_sw),
        .lui_c_in(lui), .auipc_c_in(auipc),
        .jal_c_in(jal_com_w), .jalr_c_in(jalr_com_w),
        .beq_c(beq_cu), .bneq_c(bneq_cu), .blt_c(blt_cu),
        .bge_c(bge_cu), .bltu_c(bltu_cu), .bgeu_c(bgeu_cu),
        .alu_control(alu_control),
        .beq_out(beq_if), .bneq_out(bneq_if), .blt_out(blt_if),
        .bge_out(bge_if), .bltu_out(bltu_if), .bgeu_out(bgeu_if),
        .branch_imm_addr(imm_target_w),
        .jump_pc(jump_pc_w),
        .dm_addr_o(dm_addr), .dm_wdata_o(dm_wdata),
        .dm_funct3_o(dm_funct3), .dm_rdata_i(dm_rdata)
    );
endmodule

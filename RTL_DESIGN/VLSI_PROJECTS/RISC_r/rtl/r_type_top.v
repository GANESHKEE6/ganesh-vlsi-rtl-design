`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/21/2026 08:06:23 AM
// Design Name: 
// Module Name: r_type_top
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module r_type_top(
    input clk ,
    input reset 
    );
    
    wire [ 31 : 0 ] pc ;
    wire [ 31 : 0 ] instruction_code_to_cu ;
    wire [ 31 : 0 ] instruction_code_to_dpu ;
    wire write_reg ;
    wire lw ;
    wire sw ;
    wire [5 : 0 ] alu_control ;
    wire beq_if;
    wire bneq_if ;
    wire blt_if ; 
    wire bge_if ;
    wire bltu_if ; 
    wire bgeu_if ; 
    wire beq_cu;
    wire bneq_cu ;
    wire blt_cu ; 
    wire bge_cu ;
    wire bltu_cu ; 
    wire bgeu_cu ; 
    wire [31 : 0 ] imm_target_w ;
    
    
    
    
    instruction_memory I_M(
        .clk(clk),
        .reset(reset),
        .pc(pc),
        .instruction_out_cu(instruction_code_to_cu),
        .instruction_out_dpu(instruction_code_to_dpu)
    );
    
    instruction_fetch_unit IFU(
        .clk(clk),
        .reset(reset),
        .beq(beq_if),
        .bneq(bneq_if),
        .blt(blt_if),
        .bge(bge_if),
        .bltu(bltu_if),
        .bgeu(bgeu_if),
        .imm_addr(imm_target_w),
        .pc(pc)
    );
    
    control_unit CU(
        .reset(reset),
        .instruction_to_cu(instruction_code_to_cu),
        .write_reg(write_reg),
        .lw(lw),
        .sw(sw),
        .beq(beq_cu),
        .bneq(bneq_cu),
        .blt(blt_cu),
        .bge(bge_cu),
        .bltu(bltu_cu),
        .bgeu(bgeu_cu),
        .alu_control(alu_control)
    );
    
    data_path_unit DPU(
        .clk(clk),
        .reset(reset),
        .instruction_code(instruction_code_to_dpu),
        .write_reg(write_reg),
        .lw(lw),
        .sw(sw),
        .beq_c(beq_cu),
        .bneq_c(bneq_cu),
        .blt_c(blt_cu),
        .bge_c(bge_cu),
        .bltu_c(bltu_cu),
        .bgeu_c(bgeu_cu),
        .alu_control(alu_control),
        .beq_out(beq_if),
        .bneq_out(bneq_if),
        .blt_out(blt_if),
        .bge_out(bge_if),
        .bltu_out(bltu_if),
        .bgeu_out(bgeu_if),
        .branch_imm_addr(imm_target_w)
        
    );
        
endmodule

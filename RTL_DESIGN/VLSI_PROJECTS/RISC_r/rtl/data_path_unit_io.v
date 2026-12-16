`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/21/2026 07:25:44 AM
// Design Name: 
// Module Name: data_path_unit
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


module data_path_unit_io(
    input clk , 
    input reset , 
    input [ 31 : 0 ] instruction_code ,
    input [ 31 : 0 ] pc_in ,
    input write_reg ,
    input lw , sw , lui_c_in , auipc_c_in , jal_c_in , jalr_c_in ,
    input beq_c , bneq_c , blt_c , bge_c , bltu_c , bgeu_c , 
    input [ 5 : 0 ] alu_control ,
    output  beq_out ,
    output  bneq_out , 
    output  blt_out , 
    output  bge_out , 
    output  bltu_out ,
    output  bgeu_out , 
    output [ 31 : 0 ] branch_imm_addr ,  // sign extended immediate address for branch instruction
    output wire [ 31 : 0 ] jump_pc ,
    // ---- external data bus (replaces the internal data memory) ----
    output [ 31 : 0 ] dm_addr_o ,
    output [ 31 : 0 ] dm_wdata_o ,
    output [ 2 : 0 ]  dm_funct3_o ,
    input  [ 31 : 0 ] dm_rdata_i
    );
    
    wire [4:0] rs2 ;
    wire [4:0] rs1 ;
    wire [4:0] rd ;
    wire [ 4 : 0 ] shamt ;
    wire [ 11 : 0 ] imm_value_wire  ;
    wire [ 31 : 0 ] reg_to_alu_data1 ;
    wire [ 31 : 0 ] reg_to_alu_data2 ;
    wire [ 31 : 0 ] data_out_from_alu ;
    wire [ 31 : 0 ] imm_data ; //// bit extended value from imm value of 12 bits to 32 bits 
    wire [ 31 : 0 ] imm_s ;
    wire [ 31 : 0 ] alu_to_dm ;
    wire [ 31 : 0 ] dm_to_reg_data;
    wire [ 31 : 0 ] reg_to_dm_data ;
    wire [ 31 : 0 ] lui_imm ;
    wire [ 31 : 0 ] pc_to_alu ;
    wire [ 2 : 0 ] dm_control ;
    wire [ 31 : 0 ] jal_offset ;
    wire [ 31 : 0 ] jalr_offset ; 
  
    
    assign rs1 = instruction_code[19:15];
    assign rs2 = instruction_code[24:20];
    assign dm_control = instruction_code[14:12];
    assign shamt = instruction_code[24:20];
    assign rd = instruction_code[11:7];
    assign imm_value_wire = instruction_code[31 : 20 ] ;
    assign lui_imm = { instruction_code[ 31 : 12 ] , 12'b0 } ;
    //// i type immediate data 
    assign imm_data = { { 20 { instruction_code[31]}},instruction_code[ 31 : 20] } ;
    /// store type immediate 
    assign imm_s = { { 20 { instruction_code[31]}} , instruction_code[31 : 25 ] , instruction_code[11:7]};
    assign branch_imm_addr = {{19{instruction_code[31]}}, instruction_code[31], instruction_code[7], instruction_code[30:25], instruction_code[11:8], 1'b0 };
    // jal and jalr immediates 
    assign jal_offset = { {11{instruction_code[31]}}, instruction_code[31]  , instruction_code[ 19 : 12 ] , instruction_code[20],instruction_code[30:21], 1'b0 } ;
    assign jalr_offset = { {20{instruction_code[31]}} , instruction_code[31:20]  }  ;
    
    assign beq_out  = ( data_out_from_alu == 1 && beq_c == 1 ) ? 1'b1 : 1'b0 ;
    assign bneq_out = ( data_out_from_alu == 1 && bneq_c == 1 ) ? 1'b1 : 1'b0 ; 
    assign blt_out = ( data_out_from_alu == 1 && blt_c == 1 ) ? 1'b1 : 1'b0 ;
    assign bge_out = ( data_out_from_alu == 1 && bge_c == 1 ) ? 1'b1 : 1'b0 ; 
    assign bltu_out = ( data_out_from_alu == 1 && bltu_c == 1 ) ? 1'b1 : 1'b0 ;
    assign bgeu_out = ( data_out_from_alu == 1 && bgeu_c == 1 ) ? 1'b1 : 1'b0 ; 
    assign pc_to_alu = pc_in ;
    
    
    arithemetic_logic_unit ALU(
        .src1(reg_to_alu_data1),
        .src2(reg_to_alu_data2),
        .shamt(shamt),
        .imm_data(imm_data),
        .imm_s(imm_s),
        .imm_lui(lui_imm),
        .imm_jal(jal_offset),
        .imm_jalr(jalr_offset),
        .current_pc(pc_to_alu),
        .alu_control(alu_control),
        .result( data_out_from_alu),
        .dm_addr(alu_to_dm),
        .jump_pc(jump_pc)
    );
    
    register_file RFU(
        .clk(clk),
        .reset(reset),
        .write_reg(write_reg),
        .lw(lw),
        .sw(sw),
        .lui(lui_c_in),
        .auipc(auipc_c_in),
        .jal(jal_c_in),
        .jalr(jalr_c_in),
        .rs2(rs2),
        .rs1(rs1),
        .rd(rd),
        .data_in(data_out_from_alu),
        .data_from_dm(dm_to_reg_data),
        .reg_to_dm(reg_to_dm_data),
        .read_data_1(reg_to_alu_data1),
        .read_data_2(reg_to_alu_data2)
        
    );
    
    // data memory now lives outside this module (see pynq_riscv_top.v)
    assign dm_addr_o    = alu_to_dm ;
    assign dm_wdata_o   = reg_to_dm_data ;
    assign dm_funct3_o  = dm_control ;
    assign dm_to_reg_data = dm_rdata_i ;
    
    
    
endmodule

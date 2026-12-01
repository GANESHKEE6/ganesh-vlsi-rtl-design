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


module data_path_unit(
    input clk , 
    input reset , 
    input [ 31 : 0 ] instruction_code ,
    input write_reg ,
    input lw , 
    input [ 5 : 0 ] alu_control 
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
    wire [ 31 : 0 ] alu_to_dm ;
    wire [ 31 : 0 ] dm_to_reg_data;
    
    assign rs1 = instruction_code[19:15];
    assign rs2 = instruction_code[24:20];
    assign shamt = instruction_code[24:20];
    assign rd = instruction_code[11:7];
    assign imm_value_wire = instruction_code[31 : 20 ] ;
    
    assign imm_data = { { 20 { instruction_code[31]}},instruction_code[ 31 : 20] } ;
   
    
    arithemetic_logic_unit ALU(
        .src1(reg_to_alu_data1),
        .src2(reg_to_alu_data2),
        .shamt(shamt),
        .imm_data(imm_data),
        .alu_control(alu_control),
        .result( data_out_from_alu),
        .dm_addr(alu_to_dm)
    );
    
    register_file RFU(
        .clk(clk),
        .reset(reset),
        .write_reg(write_reg),
        .lw(lw),
        .rs2(rs2),
        .rs1(rs1),
        .rd(rd),
        .data_in(data_out_from_alu),
        .data_from_dm(dm_to_reg_data),
        .read_data_1(reg_to_alu_data1),
        .read_data_2(reg_to_alu_data2)
        
    );
    
    data_memory_unit DMU(
        .reset(reset),
        .lw_control(lw),
        .dm_addr(alu_to_dm),
        .data_to_reg(dm_to_reg_data)
    );
    
    
    
endmodule

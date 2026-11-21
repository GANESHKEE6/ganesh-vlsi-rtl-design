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
    input [ 5 : 0 ] alu_control 
    );
    
    wire [4:0] rs2 ;
    wire [4:0] rs1 ;
    wire [4:0] rd ;
    wire [ 31 : 0 ] reg_to_alu_data1 ;
    wire [ 31 : 0 ] reg_to_alu_data2 ;
    wire [ 31 : 0 ] data_out_from_alu ;
    
    assign rs1 = instruction_code[19:15];
    assign rs2 = instruction_code[24:20];
    assign rd = instruction_code[11:7];
    
    
    
    
    arithemetic_logic_unit ALU(
        .src1(reg_to_alu_data1),
        .src2(reg_to_alu_data2),
        .alu_control(alu_control),
        .result( data_out_from_alu) 
    );
    
    register_file RFU(
        .clk(clk),
        .reset(reset),
        .write_reg(write_reg),
        .rs2(rs2),
        .rs1(rs1),
        .rd(rd),
        .data_in(data_out_from_alu),
        .read_data_1(reg_to_alu_data1),
        .read_data_2(reg_to_alu_data2)
        
    );
    
    
    
endmodule

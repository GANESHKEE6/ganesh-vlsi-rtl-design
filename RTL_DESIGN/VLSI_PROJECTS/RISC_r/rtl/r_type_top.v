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
        .pc(pc)
    );
    
    control_unit CU(
        .reset(reset),
        .instruction_to_cu(instruction_code_to_cu),
        .write_reg(write_reg),
        .lw(lw),
        .sw(sw),
        .alu_control(alu_control)
    );
    
    data_path_unit DPU(
        .clk(clk),
        .reset(reset),
        .instruction_code(instruction_code_to_dpu),
        .write_reg(write_reg),
        .lw(lw),
        .sw(sw),
        .alu_control(alu_control)
    );
        
endmodule

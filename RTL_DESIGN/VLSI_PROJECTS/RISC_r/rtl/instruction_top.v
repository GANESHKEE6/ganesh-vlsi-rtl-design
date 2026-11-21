`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/20/2026 10:48:59 PM
// Design Name: 
// Module Name: instruction_top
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
/*

module instruction_top(
    input clk , 
    input reset ,
    output  [ 31 : 0 ]instruction_code ,
    output [ 31 : 0 ] pc_out 
    );
    //internal wire for the pc 
    wire [ 31 : 0 ] pc ;
    
    assign pc_out = pc ;
    
    instruction_memory I_M(
        .clk(clk),
        .reset(reset),
        .pc(pc),
        .instruction_out(instruction_code)
    );
    
    instruction_fetch_unit IFU(
        .clk(clk),
        .reset(reset),
        .pc(pc)
    );
    
    
        
    
endmodule
*/
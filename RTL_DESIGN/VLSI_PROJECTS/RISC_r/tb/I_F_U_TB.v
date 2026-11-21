`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/20/2026 07:36:19 PM
// Design Name: 
// Module Name: I_F_U_TB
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


module I_F_U_TB;
    reg clk ; 
    reg reset ;
    wire [ 31 : 0 ] pc ; 
    
    instruction_fetch_unit DUT(
        .clk(clk),
        .reset(reset), 
        .pc(pc)
    );
    
    always #5 clk = ~ clk ; 
    
    initial begin 
    
    clk = 0 ; 
    
    reset = 1 ; 
    
    #30 ; 
    
    reset = 0 ; 
    
    #100 ; 
    
    $finish ;
    end
    
endmodule

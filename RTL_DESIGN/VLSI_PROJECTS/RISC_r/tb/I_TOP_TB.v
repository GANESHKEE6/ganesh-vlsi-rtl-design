`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/20/2026 10:59:01 PM
// Design Name: 
// Module Name: I_TOP_TB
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


module r_type_top_tb;
    reg clk ; 
    reg reset ;
  
    
    r_type_top DUT(
        .clk(clk),
        .reset(reset)
         );
    
    
    always #5 clk = ~clk ;
    
    initial begin 
    clk = 0 ;
    
    reset =1 ;  #20 ; 
    
    reset = 0 ;  #1000 ;
    
    $finish ; 
    
    end 
    
endmodule

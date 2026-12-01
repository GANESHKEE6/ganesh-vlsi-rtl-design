`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/04/2026 07:41:41 AM
// Design Name: 
// Module Name: pc_tb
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


module pc_tb;

    reg clk ;
    reg rst ; 
    
    wire [7:0]pc ;
    
    PC DUT(
        .clk(clk),
        .rst(rst),
        .pc(pc)
    );
    
    initial begin 
        clk = 0 ; rst = 0 ; 
    end 
    
    always #5 clk = ~clk;
    
    initial begin 
        rst = 1 ; 
        #10 ;
        rst = 0 ;
        
        #2550000 ;
        
        $finish ;
    end     
endmodule

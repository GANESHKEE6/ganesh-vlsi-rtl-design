`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/04/2026 07:38:09 AM
// Design Name: 
// Module Name: PC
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


module PC(
        input clk , rst ,
        output reg [ 7 : 0 ] pc 
    );
    
    always @(posedge clk ) 
    begin 
        if( rst )
            pc <= 8'b0; 
        else 
            pc <= pc + 8'b1 ;
    end
endmodule

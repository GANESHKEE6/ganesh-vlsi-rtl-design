`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/20/2026 07:29:47 PM
// Design Name: 
// Module Name: instruction_fetch_unit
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


module instruction_fetch_unit(
    input clk , 
    input reset , 
    output reg [ 31 : 0 ] pc 
    );
    
    always @ ( posedge clk )
    begin 
        if( reset == 1 ) 
            pc <= 32'b0 ; 
        else
            pc <= pc + 4 ; 
     end
endmodule

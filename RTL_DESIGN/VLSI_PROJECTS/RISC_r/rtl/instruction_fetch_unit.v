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
    input beq , 
    input bneq , 
    input blt ,
    input bge , 
    input bltu , 
    input bgeu , 
    input [ 31 : 0 ] imm_addr ,
    output reg [ 31 : 0 ] pc 
    );
    
    always @ ( posedge clk )
    begin 
        if( reset == 1 ) 
            pc <= 32'b0 ; 
        else if ( beq == 0 && bneq == 0 && blt == 0 && bge == 0 && bltu == 0 && bgeu == 0 ) 
            pc <= pc + 4 ; 
        else if( beq == 1 || bneq == 1 || blt == 1 || bge == 1 || bltu == 1 || bgeu == 1 ) 
            pc <= pc + imm_addr ; 
     end
endmodule

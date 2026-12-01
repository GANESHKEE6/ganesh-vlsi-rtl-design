`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/04/2026 08:09:59 AM
// Design Name: 
// Module Name: ir_rom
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


module ir_rom(
    input [ 7 : 0 ] address ,
    output [ 7 : 0 ] instruction 
    );
    
    reg [ 7 : 0 ] rom [ 0 : 255 ] ;
endmodule

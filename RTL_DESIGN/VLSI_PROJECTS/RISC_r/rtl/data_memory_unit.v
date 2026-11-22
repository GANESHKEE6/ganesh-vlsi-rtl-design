`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/22/2026 08:32:55 AM
// Design Name: 
// Module Name: data_memory_unit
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


module data_memory_unit(
    input reset , 
    input lw_control ,
    input [ 31 : 0 ] dm_addr , 
    output reg [ 31 : 0 ] data_to_reg 
    );
    
    ////internal memory ///////////
    reg [ 31 : 0 ] mem [ 63 : 0 ] ;
    
    integer i ; 
    
    always @ ( * )
    begin 
        if ( reset ) 
        begin 
            for( i = 0 ; i < 64 ; i = i + 1 )
            begin 
                mem[i] <= i + 1 ; 
            end
        end
        else if( lw_control )
            data_to_reg <= mem[dm_addr] ;
    end
             
endmodule

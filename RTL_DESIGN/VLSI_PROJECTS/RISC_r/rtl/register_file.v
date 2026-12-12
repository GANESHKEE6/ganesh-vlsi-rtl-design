`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/20/2026 11:35:26 PM
// Design Name: 
// Module Name: register_file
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


module register_file(
    input clk , 
    input reset , 
    input write_reg ,
    input lw , sw , lui , auipc , jal  , jalr ,
    input [ 4 : 0 ] rs2 , 
    input [ 4 : 0 ]rs1 , 
    input [ 4 : 0 ] rd ,
    input[ 31 : 0 ]data_in ,
    input [ 31 : 0 ] data_from_dm ,
    output  [ 31 : 0 ] reg_to_dm ,
    output [ 31 : 0 ] read_data_1  ,
    output  [ 31 : 0 ] read_data_2 
 
    );
    
    reg [ 31 : 0 ] mem [31 : 0 ] ;
    
    integer i ; 
    
    initial 
        begin 
            for( i = 0 ; i < 32 ; i = i + 1 ) 
                mem[i] = 32'b0 ; 
        end
    always @(posedge clk )
    begin 
        
        if(!reset && write_reg && rd != 5'b00000 )
        begin   
            if(lw)
                mem[rd] <=data_from_dm ;
            else if ( lui || auipc )
                mem[rd] <= data_in ;
            else if( jal || jalr ) 
                mem[rd] <= data_in ;
            else
                mem[rd] <= data_in ; 
        end
        
        
            
    end
    
    assign read_data_1 = mem[rs1] ; 
    assign read_data_2 = mem[rs2] ; 
    assign reg_to_dm = ( rs2 == 0 ) ? 32'b0 : mem[rs2] ;
    
endmodule

`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/20/2026 11:46:23 PM
// Design Name: 
// Module Name: arithemetic_logic_unit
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
/////////////////////////////////////////////////////////////////////////////////


module arithemetic_logic_unit(
    input [ 31 : 0 ] src1 , 
    input [ 31 : 0 ] src2 , 
    input [ 5 : 0 ]alu_control , 
    output reg [ 31 : 0 ] result 
    );
    
    always@ ( * ) 
        begin 
            case ( alu_control ) 
            
                6'b000_001 :
                begin 
                    result = src1 + src2 ; // addition 
                end 
                
                6'b000_010 :
                begin 
                    result = src1 - src2 ; // subtraction 
                end 
                
                6'b000_011 :
                begin 
                    result = src1 << src2 ; // shift left logical 
                end 
                
                6'b000_100 : 
                begin 
                    result = ( src1 < src2 ) ? 1 : 0 ;  //set less than 
                end 
                
                6'b000_101 :
                begin
                    // set less than unsigned 
                end
                
                6'b000_110 :
                begin 
                    result = src1 ^ src2 ; // xor operation 
                end
                
                6'b000_111 :
                begin 
                    result = src1 >> src2 ; // shift right logical 
                end
                
                6'b001_000 : 
                begin 
                    result = src1 >>> src2 ; // shift right arithemetic 
                end 
                
                6'b001_001 :
                begin 
                    result = src1 | src2 ; // or operation 
                end
                
                6'b001_010 : 
                begin 
                    result = src1 & src2 ; // and operation 
                end
                
                default :
                    result = 32'b0 ;
                    
                
              endcase 
           end
           
endmodule
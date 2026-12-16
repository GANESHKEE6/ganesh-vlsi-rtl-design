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
    input [ 4 : 0 ] shamt ,
    input [ 31 : 0 ] imm_data , 
    input [ 31 : 0 ] imm_s ,
    input [ 31 : 0 ] imm_lui ,
    input [ 31 : 0 ] imm_jal , 
    input [ 31 : 0 ] imm_jalr , 
    input [ 31 : 0 ] current_pc ,  
    input [ 5 : 0 ]alu_control , 
    output reg [ 31 : 0 ] result ,
    output reg [ 31 : 0 ] dm_addr ,
    output reg [ 31 : 0 ] jump_pc 
    );
    
    always@ ( * ) 
        begin 
            result = 32'b0 ;
            dm_addr = 32'b0 ;
            jump_pc = 32'b0 ; 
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
                    result = src1 << src2[4:0] ; // shift left logical 
                end 
                
                6'b000_100 : 
                begin 
                    result = ( $signed(src1) < $signed(src2) ) ? 32'b1 : 32'b0 ;  //set less than 
                end 
                
                6'b000_101 :
                begin
                    result = ( src1 < src2 ) ? 32'b1 : 32'b0 ;// set less than unsigned 
                end
                
                6'b000_110 :
                begin 
                    result = src1 ^ src2 ; // xor operation 
                end
                
                6'b000_111 :
                begin 
                    result = src1 >> src2[4:0] ; // shift right logical 
                end
                
                6'b001_000 : 
                begin 
                    result = $signed(src1) >>> src2[4:0]  ; // shift right arithemetic 
                end 
                
                6'b001_001 :
                begin 
                    result = src1 | src2 ; // or operation 
                end
                
                6'b001_010 : 
                begin 
                    result = src1 & src2 ; // and operation 
                end
                
                6'b001_011 :
                    result = src1 + imm_data ; // add immediate 
                6'b001_100 :
                    result = ( $signed(src1) < $signed(imm_data) ) ? 32'b1 : 32'b0 ; // slt immediate
                6'b001_101 :
                    result = ( src1 < imm_data ) ? 32'b1 : 32'b0 ; // sltu immediate 
                6'b001_110 :
                    result = src1 ^ imm_data ; // exor immediate
                6'b001_111 :
                    result = src1 | imm_data ; // or immediate 
                6'b010_000 :
                    result = src1 & imm_data ; // and immediate 
                6'b010_001 :
                    result = src1 << shamt ; // slli
                6'b010_010 :
                    result = src1 >> shamt ; // srli
                6'b010_011 :
                    result = $signed(src1) >>> shamt ; // srai
                6'b010_100 :
                    dm_addr = src1 + imm_data ; // lb
                6'b010_101 :
                    dm_addr = src1 + imm_data ; // lh
                6'b010_110 :
                    dm_addr = src1 + imm_data ; //lw 
                6'b010_111 :
                    dm_addr = src1 + imm_data ;
                6'b011_000 :
                    dm_addr = src1 + imm_data ;
                6'b011_001 : 
                    dm_addr = src1 + imm_s  ; // sb
                6'b011_010 :
                    dm_addr = src1 + imm_s ; // sh 
                6'b011_011 :
                    dm_addr = src1 + imm_s ; // sw 
                6'b011_100 :
                    result = ( src1 == src2 ) ? 32'b1 : 32'b0 ; // BEQ 
                6'b011_101 :
                    result = ( src1 != src2 ) ? 32'b1 : 32'b0 ; // BNEQ
                6'b011_110 : 
                    result = ($signed(src1) < $signed(src2)) ? 32'b1 : 32'b0 ; //BLT
                6'b011_111 :                                                                                                                  
                    result =  ( $signed(src1) >= $signed(src2) ) ? 32'b1 : 32'b0 ;//BGE
                6'b100_000 :
                    result = ( src1 < src2 ) ? 32'b1 : 32'b0 ; // BLTU
                6'b100_001 : 
                    result = ( src1 >= src2 ) ? 32'b1 : 32'b0 ; //BGEU
                6'b100_010 :
                    result = imm_lui ; // upper immediate value paassing lui
                6'b100_011 :
                    result = imm_lui  + current_pc ; // upper immedigte value passign auipc
                6'b100_100 :
                begin
                    result =  32'd4 + current_pc ; 
                    jump_pc = current_pc + imm_jal  ;
                end
                6'b100_101 :
                begin 
                    result = 32'd4 + current_pc ; 
                    jump_pc = (src1  + imm_jalr) & 32'hFF_FF_FF_FE ;
                end
                default :
                    result = 32'b0 ;
              endcase 
           end
           
endmodule
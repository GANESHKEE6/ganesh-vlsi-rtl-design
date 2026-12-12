`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/20/2026 11:13:10 PM
// Design Name: 
// Module Name: control_unit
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


module control_unit(
    input reset ,
    input [ 31 : 0 ] instruction_to_cu,
    output reg write_reg ,
    output reg lw, sw , lui_c , auipc_c , 
    output reg jal_c , jalr_c ,
    output reg beq , bneq , blt , bge , bltu , bgeu ,
    output reg [ 5 : 0 ] alu_control  
    
    );
    
    wire [ 6 : 0 ] funct7 ; 
    wire [ 2 : 0 ] funct3 ;
    wire [ 6 : 0 ] opcode ; 
    
    assign funct7 = instruction_to_cu [31 : 25 ] ;
    assign funct3 = instruction_to_cu [14 : 12 ] ;
    assign opcode = instruction_to_cu [ 6 : 0 ] ;
    
    
  
    always @ ( * )
    begin 
    
        alu_control = 6'b000_000 ;
        write_reg = 1'b0 ;
        lw= 1'b0 ;
        sw = 1'b0;
        beq = 1'b0 ; 
        bneq = 1'b0 ;
        blt = 1'b0 ; 
        bge = 1'b0 ;
        bltu = 1'b0 ; 
        bgeu = 1'b0 ;
        lui_c = 1'b0 ;
        auipc_c = 1'b0 ;
        jal_c = 1'b0 ; 
        jalr_c = 1'b0 ;
        
        /////////////////////////////////////
        //////////R- type instructios////////
        ///////////////////////////////////// 
        if(reset )
        begin 
            alu_control = 6'b000_000 ;
            write_reg  = 1'b0 ; 
            lw = 1'b0 ;
            sw = 1'b0;
        end
        else if ( opcode == 7'b0110011 )
        begin 
        
        write_reg = 1'b1 ;
        lw = 1'b0 ;
            
        case ( funct3 )
        
        3'b000 :
        
        begin 
            if ( funct7 == 0 )
                alu_control = 6'b000_001 ; // addition
            else if( funct7 == 7'b0100000 ) 
                alu_control = 6'b000_010 ; // subtraction
        end
        
                
        3'b001 :
        begin 
            if( funct7 == 0 ) 
                alu_control = 6'b000_011 ; // shift left logical 
        end     
        
        3'b010 :
        begin 
            if( funct7 == 0 ) 
                alu_control = 6'b000_100 ; // set less than 
        end 
        
        3'b011 : 
        begin 
            if( funct7 == 0 ) 
                alu_control = 6'b000_101 ; // let less than unsigned 
        end 
            
        3'b100 :
        begin 
            if ( funct7 == 0 ) 
                alu_control = 6'b000_110 ; // x or operation 
        end
        
        3'b101 :
        begin 
            if ( funct7 == 0 )
                alu_control = 6'b000_111 ; // shift right logical 
            else if ( funct7 == 7'b010_0000 )
                alu_control = 6'b001_000 ; // shift right arithemetic 
        end
        
        
        3'b110 :
        begin   
            if ( funct7 == 0 ) 
                alu_control = 6'b001_001 ; // or operation 
                
        end 
        
        3'b111 :
        begin 
            if ( funct7 == 0 ) 
                alu_control = 6'b001_010 ; // and operation  operation 
        end
        default :
            begin 
                alu_control = 6'b000_000 ;
            end
      endcase
      
     end
     
     /////////////////////////////////////////////////////
     /////////I - type instrucion ////////////////////////
     /////////////////////////////////////////////////////
     
     /////////////////////////////////////////////////////
     //////////// I - TYPE ARITHMETIC AND LOCICAL ////////
     else if( opcode == 7'b001_0011)
     begin
     write_reg = 1'b1 ;
     case(funct3)
     
     3'b000:
        alu_control = 6'b001_011 ; // AddI 
     3'b010:
        alu_control = 6'b001_100 ; //SLTI
     3'b011:
        alu_control = 6'b001_101 ; //SLTIU
     3'b100:
        alu_control = 6'b001_110 ; // XORI
     3'b110:
        alu_control = 6'b001_111 ; //ORI
     3'b111:
        alu_control = 6'b010_000 ; // ANDI
     3'b001:
        alu_control = 6'b010_001 ; // SLLI
     3'b101:
        begin 
            if(funct7 == 7'b0000_000)
                alu_control = 6'b010_010 ; // SRLI
            else if(funct7 == 7'b0100_000)
                alu_control = 6'b010_011 ; // SRAI
        end
     default : 
        begin 
            alu_control = 6'b000_000 ; // default 
        end
        
     endcase 
     
     end
     
     ////////I - type load instruction /////////
     else if( opcode ==  7'b000_0011)
     begin
     write_reg = 1'b1 ;
     lw = 1'b1 ; 
     case(funct3)
     3'b000 :
        alu_control = 6'b010_100 ; // load byte      
     3'b001 : 
        alu_control = 6'b010_101 ; // load half word 
     3'b010 :
        alu_control = 6'b010_110 ; // load word 
     3'b100 :
        alu_control = 6'b010_111 ; // load byte unsigned     
     3'b101 :
        alu_control = 6'b011_000 ; // load half word unsigned 
     default:
        begin 
         alu_control = 6'b000_000 ; // defult 
        end
        
     endcase
     
     end
     
     //////////////////////////////////////////////////////////
     /////////////////S - TYPE INSTRUCTION/////////////////////
     //////////////////////////////////////////////////////////
     
     else if ( opcode == 7'b010_0011)
     begin  
     write_reg = 1'b0 ;
     sw = 1'b1 ; 
     case(funct3)
     3'b000 :
         alu_control = 6'b011_001 ; // sb
     3'b001 :  
        alu_control = 6'b011_010 ; // sh 
     3'b010 : 
        alu_control = 6'b011_011 ; // sw
     default :
        sw = 1'b0 ; 
     endcase
     end
     
     ////////////////////////////////////////////////////////////
     //////////////////B - TYPE CONTROL SIGNAL //////////////////
     ////////////////////////////////////////////////////////////
     
     else if( opcode == 7'b1100011)
     begin
      
     case(funct3)
     
     3'b000 :// BEQ 
     begin 
        alu_control = 6'b011_100 ;
        beq = 1'b1 ; 
        bneq = 1'b0 ;
        blt = 1'b0 ; 
        bge = 1'b0 ;
        bltu = 1'b0 ; 
        bgeu = 1'b0 ;
     end
         
     3'b001 : // BNEQ
     begin
     alu_control = 6'b011_101 ;  
     beq = 1'b0 ; 
     bneq = 1'b1 ;
     blt = 1'b0 ; 
     bge = 1'b0 ;
     bltu = 1'b0 ; 
     bgeu = 1'b0 ;
     end
     
     3'b100 : 
     begin
     alu_control = 6'b011_110 ; // BLT 
     beq = 1'b0 ; 
     bneq = 1'b0 ;
     blt = 1'b1 ; 
     bge = 1'b0 ;
     bltu = 1'b0 ; 
     bgeu = 1'b0 ;
     end
     
     3'b101 :
     begin
     alu_control = 6'b011_111 ; // BGE
     beq = 1'b0 ; 
     bneq = 1'b0 ;
     blt = 1'b0 ; 
     bge = 1'b1 ;
     bltu = 1'b0 ; 
     bgeu = 1'b0 ;
     end
     
     
     3'b110 :  // BLTU  
     begin 
     alu_control = 6'b100_000 ;
     beq = 1'b0; 
     bneq = 1'b0;
     blt = 1'b0; 
     bge = 1'b0;
     bltu = 1'b1; 
     bgeu = 1'b0;
     end
     
     3'b111 :
     begin
     alu_control = 6'b100_001 ; // BGEU 
     beq = 1'b0; 
     bneq = 1'b0;
     blt = 1'b0; 
     bge = 1'b0;
     bltu = 1'b0; 
     bgeu = 1'b1;
     end
     
     default : alu_control = 6'b000_000 ; 
     endcase 
     end
     
     else if( opcode == 7'b011_0111 )
     begin
        write_reg = 1'b1 ;
        lui_c = 1'b1 ;
        alu_control = 6'b100_010 ; // lui 
     end 
     else if( opcode == 7'b001_0111 )
     begin 
        write_reg = 1'b1 ; 
        auipc_c = 1'b1 ;
        alu_control = 6'b100_011 ; // auipc 
     end
     //////////////////////////////////////
     /////jal instrcution decoding ////////
     
     else if( opcode == 7'b110_1111)
     begin   
        jal_c = 1'b1 ;
        jalr_c = 1'b0 ; 
        write_reg = 1'b1 ;
        alu_control = 6'b100_100 ; // jal 
     end
     
     else if ( opcode == 7'b110_0111)
     begin 
     if( funct3 == 3'b000 ) 
     begin 
        jalr_c = 1'b1 ; 
        jal_c = 1'b0 ;
        write_reg = 1'b1 ;
        alu_control = 6'b100_101 ; // jalr
     end
     end
     end
     
  
endmodule

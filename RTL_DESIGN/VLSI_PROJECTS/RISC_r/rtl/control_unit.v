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
    output reg lw, 
    output reg [ 5 : 0 ]alu_control  
    
    );
    
    wire [ 6 : 0 ] funct7 ; 
    wire [ 2 : 0 ] funct3 ;
    wire [ 6 : 0 ] opcode ; 
    
    assign funct7 = instruction_to_cu [31 : 25 ] ;
    assign funct3 = instruction_to_cu [14 : 12 ] ;
    assign opcode = instruction_to_cu [ 6 : 0 ] ;
    
    
    always@(reset)
        begin 
            if(reset)
                alu_control = 6'b000_000 ; 
        end
    always @ ( * )
    begin 
        /////////////////////////////////////
        //////////R- type instructios////////
        ///////////////////////////////////// 
        
        if ( opcode == 7'b0110011 )
        begin 
        
        write_reg = 1'b1 ;
            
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
            else if ( funct7 == 64 )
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
        
      endcase
      
     end
     
     /////////////////////////////////////////////////////
     /////////I - type instrucion ////////////////////////
     /////////////////////////////////////////////////////
     
     
     if( opcode ==  7'b000_0011)
     begin
     write_reg = 1'b1 ;
     lw = 1'b1 ; 
     case(funct3)
     3'b000 :
        alu_control = 6'b001_011 ; // load byte      
     3'b001 : 
        alu_control = 6'b001_100 ; // load half word 
     3'b010 :
        alu_control = 6'b001_101 ; // load word 
     3'b100 :
        alu_control = 6'b001_110 ; // load byte unsigned     
     3'b101 :
        alu_control = 6'b001_111 ; // load half word unsigned 
     default:
        alu_control = 6'b000_000 ; // defult 
     endcase
     end
     end
endmodule

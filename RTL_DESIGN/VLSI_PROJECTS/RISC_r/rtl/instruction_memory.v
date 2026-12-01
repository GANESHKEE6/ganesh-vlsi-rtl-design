`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/20/2026 03:35:53 PM
// Design Name: 
// Module Name: instruction_memory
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


module instruction_memory(
    input clk , 
    input reset , 
    input [ 31 : 0 ] pc ,
    output [ 31 : 0 ] instruction_out_cu, 
    output [ 31 : 0 ] instruction_out_dpu
    );
    
    // internal memory unit 
    
    reg [ 7 : 0 ] mem [ 99 : 0 ] ; 
    
    assign  instruction_out_cu = { mem[pc+3] , mem[pc+2] , mem[pc+1] , mem[pc] };
    assign  instruction_out_dpu = { mem[pc+3] , mem[pc+2] , mem[pc+1] , mem[pc] };
    always @( posedge clk ) 
    begin 
    
    if ( reset == 1 ) 
    begin 
        
        //LW x1, 1(x0)
        mem[3] = 8'h00 ;
        mem[2] = 8'h10 ; 
        mem[1] = 8'h20 ;
        mem[0] = 8'h83 ;
        
        //LW x2, 2(x0)
        mem[7] = 8'h00 ;
        mem[6] = 8'h20 ;
        mem[5] = 8'h21 ;
        mem[4] = 8'h03 ;
        
        //ADD x3, x1, x2
        mem[11] = 8'h00 ;
        mem[10] = 8'h20 ;
        mem[9] = 8'h81;
        mem[8] = 8'hb3 ;
        
        // Instruction 4: ADDI x4, x1, 5
        mem[15] = 8'h00;
        mem[14] = 8'h50;
        mem[13] = 8'h82;
        mem[12] = 8'h13;


        // Instruction 5: XORI x5, x2, 0x00F
        mem[19] = 8'h00;
        mem[18] = 8'hF1;
        mem[17] = 8'h42;
        mem[16] = 8'h93;


        // Instruction 6: ANDI x6, x3, 0x0FF
        mem[23] = 8'h0F;
        mem[22] = 8'hF1;
        mem[21] = 8'hF3;
        mem[20] = 8'h13;
        
        
                
    end
    
    end
         
endmodule

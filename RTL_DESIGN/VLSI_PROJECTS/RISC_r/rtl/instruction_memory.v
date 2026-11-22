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
        // setting 32 - bit add instruction
        // 0x_00_20_81_b3
        mem[3] = 8'h00 ;
        mem[2] = 8'h20 ; 
        mem[1] = 8'h81 ;
        mem[0] = 8'hb3 ;
        
        
        //setting 32 - bit sub instruction 
        
        mem[7] = 8'h40 ;
        mem[6] = 8'h42 ;
        mem[5] = 8'h03 ;
        mem[4] = 8'h33 ;
        
        //set less than
        mem[11] = 8'h00 ;
        mem[10] = 8'h74 ;
        mem[9] = 8'h14 ;
        mem[8] = 8'hb3 ;
        
        //xor
        mem[15] = 8'h01 ;
        mem[14] = 8'h08 ;
        mem[13] = 8'ha9 ;
        mem[12] = 8'h33 ;
        
        // load word 
        mem[19] = 8'h00 ;
        mem[18] = 8'h10 ; 
        mem[17] = 8'h20 ; 
        mem[16] = 8'h83 ;
        
    end
    
    end
         
endmodule

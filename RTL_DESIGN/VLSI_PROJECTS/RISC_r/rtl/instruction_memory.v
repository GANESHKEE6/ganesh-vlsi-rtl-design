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
// ADDI x5, x0, 5
mem[0] = 8'h93; mem[1] = 8'h02;
mem[2] = 8'h50; mem[3] = 8'h00;

// ADDI x6, x0, 10
mem[4] = 8'h13; mem[5] = 8'h03;
mem[6] = 8'hA0; mem[7] = 8'h00;

// ADD x7, x5, x6
mem[8] = 8'hB3; mem[9] = 8'h83;
mem[10] = 8'h62; mem[11] = 8'h00;

// ADDI x8, x0, 15
mem[12] = 8'h13; mem[13] = 8'h04;
mem[14] = 8'hF0; mem[15] = 8'h00;

// BEQ x7, x8, +8
mem[16] = 8'h63; mem[17] = 8'h84;
mem[18] = 8'h83; mem[19] = 8'h00;

// ADDI x9, x0, 1
mem[20] = 8'h93; mem[21] = 8'h04;
mem[22] = 8'h10; mem[23] = 8'h00;

// SUB x10, x7, x5
mem[24] = 8'h33; mem[25] = 8'h85;
mem[26] = 8'h53; mem[27] = 8'h40;

// SW x5, 0(x0)
mem[28] = 8'h23; mem[29] = 8'h20;
mem[30] = 8'h50; mem[31] = 8'h00;

// SW x6, 4(x0)
mem[32] = 8'h23; mem[33] = 8'h22;
mem[34] = 8'h60; mem[35] = 8'h00;

// SW x7, 8(x0)
mem[36] = 8'h23; mem[37] = 8'h24;
mem[38] = 8'h70; mem[39] = 8'h00;

// SW x10, 12(x0)
mem[40] = 8'h23; mem[41] = 8'h26;
mem[42] = 8'hA0; mem[43] = 8'h00;

// LW x11, 8(x0)
mem[44] = 8'h83; mem[45] = 8'h25;
mem[46] = 8'h80; mem[47] = 8'h00;

// BNE x11, x6, +8
mem[48] = 8'h63; mem[49] = 8'h94;
mem[50] = 8'h65; mem[51] = 8'h00;

// ADDI x12, x0, 1
mem[52] = 8'h13; mem[53] = 8'h06;
mem[54] = 8'h10; mem[55] = 8'h00;

// ADDI x13, x0, 7
mem[56] = 8'h93; mem[57] = 8'h06;
mem[58] = 8'h70; mem[59] = 8'h00;

// BNE x11, x7, +8
mem[60] = 8'h63; mem[61] = 8'h94;
mem[62] = 8'h75; mem[63] = 8'h00;

// ADDI x14, x0, 1
mem[64] = 8'h13; mem[65] = 8'h07;
mem[66] = 8'h10; mem[67] = 8'h00;

// SW x14, 16(x0)
mem[68] = 8'h23; mem[69] = 8'h28;
mem[70] = 8'hE0; mem[71] = 8'h00;

// SW x12, 20(x0)
mem[72] = 8'h23; mem[73] = 8'h2A;
mem[74] = 8'hC0; mem[75] = 8'h00;
        
    end
    
    end
         
endmodule

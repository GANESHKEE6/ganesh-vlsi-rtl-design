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
    
    reg [ 7 : 0 ] mem [ 430 : 0 ] ; 
    
    assign  instruction_out_cu = { mem[pc+3] , mem[pc+2] , mem[pc+1] , mem[pc] };
    assign  instruction_out_dpu = { mem[pc+3] , mem[pc+2] , mem[pc+1] , mem[pc] };
    always @( posedge clk ) 
    begin 
    
    if ( reset == 1 ) 
    begin

    // ===== SETUP =====
    // 00: addi x1,x0,-8        | x1 = -8 = 0xFFFFFFF8
    mem[0]   = 8'h93; mem[1]   = 8'h00; mem[2]   = 8'h80; mem[3]   = 8'hFF;
    // 04: addi x2,x0,3         | x2 = 3
    mem[4]   = 8'h13; mem[5]   = 8'h01; mem[6]   = 8'h30; mem[7]   = 8'h00;
    // 08: addi x0,x0,5         | write to x0 ignored, x0 = 0
    mem[8]   = 8'h13; mem[9]   = 8'h00; mem[10]  = 8'h50; mem[11]  = 8'h00;

    // ===== R-TYPE =====
    // 0C: add x3,x1,x2         | x3 = 0xFFFFFFFB
    mem[12]  = 8'hB3; mem[13]  = 8'h81; mem[14]  = 8'h20; mem[15]  = 8'h00;
    // 10: sub x4,x1,x2         | x4 = 0xFFFFFFF5
    mem[16]  = 8'h33; mem[17]  = 8'h82; mem[18]  = 8'h20; mem[19]  = 8'h40;
    // 14: sll x5,x1,x2         | x5 = x1 << 3 = 0xFFFFFFC0
    mem[20]  = 8'hB3; mem[21]  = 8'h92; mem[22]  = 8'h20; mem[23]  = 8'h00;
    // 18: slt x6,x1,x2         | x6 = (-8 < 3 signed) = 1
    mem[24]  = 8'h33; mem[25]  = 8'hA3; mem[26]  = 8'h20; mem[27]  = 8'h00;
    // 1C: sltu x7,x1,x2        | x7 = (0xFFFFFFF8 < 3 unsigned) = 0
    mem[28]  = 8'hB3; mem[29]  = 8'hB3; mem[30]  = 8'h20; mem[31]  = 8'h00;
    // 20: xor x8,x1,x2         | x8 = 0xFFFFFFFB
    mem[32]  = 8'h33; mem[33]  = 8'hC4; mem[34]  = 8'h20; mem[35]  = 8'h00;
    // 24: srl x9,x1,x2         | x9 = x1 >> 3 logical = 0x1FFFFFFF
    mem[36]  = 8'hB3; mem[37]  = 8'hD4; mem[38]  = 8'h20; mem[39]  = 8'h00;
    // 28: sra x10,x1,x2        | x10 = x1 >>> 3 arithmetic = 0xFFFFFFFF
    mem[40]  = 8'h33; mem[41]  = 8'hD5; mem[42]  = 8'h20; mem[43]  = 8'h40;
    // 2C: or x11,x1,x2         | x11 = 0xFFFFFFFB
    mem[44]  = 8'hB3; mem[45]  = 8'hE5; mem[46]  = 8'h20; mem[47]  = 8'h00;
    // 30: and x12,x1,x2        | x12 = 0
    mem[48]  = 8'h33; mem[49]  = 8'hF6; mem[50]  = 8'h20; mem[51]  = 8'h00;

    // ===== I-TYPE ALU =====
    // 34: addi x13,x1,100      | x13 = 0x5C
    mem[52]  = 8'h93; mem[53]  = 8'h86; mem[54]  = 8'h40; mem[55]  = 8'h06;
    // 38: slti x14,x1,0        | x14 = (-8 < 0) = 1
    mem[56]  = 8'h13; mem[57]  = 8'hA7; mem[58]  = 8'h00; mem[59]  = 8'h00;
    // 3C: sltiu x15,x2,-1      | x15 = (3 < 0xFFFFFFFF unsigned) = 1
    mem[60]  = 8'h93; mem[61]  = 8'h37; mem[62]  = 8'hF1; mem[63]  = 8'hFF;
    // 40: xori x16,x1,0xF      | x16 = 0xFFFFFFF7
    mem[64]  = 8'h13; mem[65]  = 8'hC8; mem[66]  = 8'hF0; mem[67]  = 8'h00;
    // 44: ori x17,x2,0x70      | x17 = 0x73
    mem[68]  = 8'h93; mem[69]  = 8'h68; mem[70]  = 8'h01; mem[71]  = 8'h07;
    // 48: andi x18,x1,0xFF     | x18 = 0xF8
    mem[72]  = 8'h13; mem[73]  = 8'hF9; mem[74]  = 8'hF0; mem[75]  = 8'h0F;
    // 4C: slli x19,x2,4        | x19 = 0x30
    mem[76]  = 8'h93; mem[77]  = 8'h19; mem[78]  = 8'h41; mem[79]  = 8'h00;
    // 50: srli x20,x1,4        | x20 = 0x0FFFFFFF
    mem[80]  = 8'h13; mem[81]  = 8'hDA; mem[82]  = 8'h40; mem[83]  = 8'h00;
    // 54: srai x21,x1,4        | x21 = 0xFFFFFFFF
    mem[84]  = 8'h93; mem[85]  = 8'hDA; mem[86]  = 8'h40; mem[87]  = 8'h40;

    // ===== U-TYPE =====
    // 58: lui x22,0xABCDE      | x22 = 0xABCDE000
    mem[88]  = 8'h37; mem[89]  = 8'hEB; mem[90]  = 8'hCD; mem[91]  = 8'hAB;
    // 5C: auipc x23,1          | x23 = 0x5C + 0x1000 = 0x105C
    mem[92]  = 8'h97; mem[93]  = 8'h1B; mem[94]  = 8'h00; mem[95]  = 8'h00;

    // ===== STORES =====
    // 60: lui x24,0xFEDC9      | x24 = 0xFEDC9000
    mem[96]  = 8'h37; mem[97]  = 8'h9C; mem[98]  = 8'hDC; mem[99]  = 8'hFE;
    // 64: addi x24,x24,-0x77B  | x24 = 0xFEDC8885
    mem[100] = 8'h13; mem[101] = 8'h0C; mem[102] = 8'h5C; mem[103] = 8'h88;
    // 68: sw x24,16(x0)        | dmem[16..19] = 85 88 DC FE
    mem[104] = 8'h23; mem[105] = 8'h28; mem[106] = 8'h80; mem[107] = 8'h01;
    // 6C: sb x24,20(x0)        | dmem[20] = 85
    mem[108] = 8'h23; mem[109] = 8'h0A; mem[110] = 8'h80; mem[111] = 8'h01;
    // 70: sh x24,24(x0)        | dmem[24..25] = 85 88
    mem[112] = 8'h23; mem[113] = 8'h1C; mem[114] = 8'h80; mem[115] = 8'h01;

    // ===== LOADS =====
    // 74: lw x25,16(x0)        | x25 = 0xFEDC8885
    mem[116] = 8'h83; mem[117] = 8'h2C; mem[118] = 8'h00; mem[119] = 8'h01;
    // 78: lb x26,16(x0)        | x26 = 0xFFFFFF85 (sign-extended)
    mem[120] = 8'h03; mem[121] = 8'h0D; mem[122] = 8'h00; mem[123] = 8'h01;
    // 7C: lbu x27,16(x0)       | x27 = 0x00000085 (zero-extended)
    mem[124] = 8'h83; mem[125] = 8'h4D; mem[126] = 8'h00; mem[127] = 8'h01;
    // 80: lh x28,16(x0)        | x28 = 0xFFFF8885 (sign-extended)
    mem[128] = 8'h03; mem[129] = 8'h1E; mem[130] = 8'h00; mem[131] = 8'h01;
    // 84: lhu x29,16(x0)       | x29 = 0x00008885 (zero-extended)
    mem[132] = 8'h83; mem[133] = 8'h5E; mem[134] = 8'h00; mem[135] = 8'h01;

    // ===== BRANCHES TAKEN (poison addi must be skipped) =====
    // 88: beq x2,x2,+8         | taken
    mem[136] = 8'h63; mem[137] = 8'h04; mem[138] = 8'h21; mem[139] = 8'h00;
    // 8C: addi x31,x31,1       | poison, skipped
    mem[140] = 8'h93; mem[141] = 8'h8F; mem[142] = 8'h1F; mem[143] = 8'h00;
    // 90: bne x1,x2,+8         | taken
    mem[144] = 8'h63; mem[145] = 8'h94; mem[146] = 8'h20; mem[147] = 8'h00;
    // 94: addi x31,x31,1       | poison, skipped
    mem[148] = 8'h93; mem[149] = 8'h8F; mem[150] = 8'h1F; mem[151] = 8'h00;
    // 98: blt x1,x2,+8         | taken (-8 < 3 signed)
    mem[152] = 8'h63; mem[153] = 8'hC4; mem[154] = 8'h20; mem[155] = 8'h00;
    // 9C: addi x31,x31,1       | poison, skipped
    mem[156] = 8'h93; mem[157] = 8'h8F; mem[158] = 8'h1F; mem[159] = 8'h00;
    // A0: bge x2,x1,+8         | taken (3 >= -8 signed)
    mem[160] = 8'h63; mem[161] = 8'h54; mem[162] = 8'h11; mem[163] = 8'h00;
    // A4: addi x31,x31,1       | poison, skipped
    mem[164] = 8'h93; mem[165] = 8'h8F; mem[166] = 8'h1F; mem[167] = 8'h00;
    // A8: bltu x2,x1,+8        | taken (3 < 0xFFFFFFF8 unsigned)
    mem[168] = 8'h63; mem[169] = 8'h64; mem[170] = 8'h11; mem[171] = 8'h00;
    // AC: addi x31,x31,1       | poison, skipped
    mem[172] = 8'h93; mem[173] = 8'h8F; mem[174] = 8'h1F; mem[175] = 8'h00;
    // B0: bgeu x1,x2,+8        | taken (0xFFFFFFF8 >= 3 unsigned)
    mem[176] = 8'h63; mem[177] = 8'hF4; mem[178] = 8'h20; mem[179] = 8'h00;
    // B4: addi x31,x31,1       | poison, skipped
    mem[180] = 8'h93; mem[181] = 8'h8F; mem[182] = 8'h1F; mem[183] = 8'h00;

    // ===== BRANCHES NOT TAKEN (addi x31,+16 must execute) =====
    // B8: beq x1,x2,+8         | not taken
    mem[184] = 8'h63; mem[185] = 8'h84; mem[186] = 8'h20; mem[187] = 8'h00;
    // BC: addi x31,x31,16      | executes, x31 += 0x10
    mem[188] = 8'h93; mem[189] = 8'h8F; mem[190] = 8'h0F; mem[191] = 8'h01;
    // C0: bne x2,x2,+8         | not taken
    mem[192] = 8'h63; mem[193] = 8'h14; mem[194] = 8'h21; mem[195] = 8'h00;
    // C4: addi x31,x31,16      | executes
    mem[196] = 8'h93; mem[197] = 8'h8F; mem[198] = 8'h0F; mem[199] = 8'h01;
    // C8: blt x2,x1,+8         | not taken (3 < -8 false)
    mem[200] = 8'h63; mem[201] = 8'h44; mem[202] = 8'h11; mem[203] = 8'h00;
    // CC: addi x31,x31,16      | executes
    mem[204] = 8'h93; mem[205] = 8'h8F; mem[206] = 8'h0F; mem[207] = 8'h01;
    // D0: bge x1,x2,+8         | not taken (-8 >= 3 false)
    mem[208] = 8'h63; mem[209] = 8'hD4; mem[210] = 8'h20; mem[211] = 8'h00;
    // D4: addi x31,x31,16      | executes
    mem[212] = 8'h93; mem[213] = 8'h8F; mem[214] = 8'h0F; mem[215] = 8'h01;
    // D8: bltu x1,x2,+8        | not taken (0xFFFFFFF8 < 3 false)
    mem[216] = 8'h63; mem[217] = 8'hE4; mem[218] = 8'h20; mem[219] = 8'h00;
    // DC: addi x31,x31,16      | executes
    mem[220] = 8'h93; mem[221] = 8'h8F; mem[222] = 8'h0F; mem[223] = 8'h01;
    // E0: bgeu x2,x1,+8        | not taken (3 >= 0xFFFFFFF8 false)
    mem[224] = 8'h63; mem[225] = 8'h74; mem[226] = 8'h11; mem[227] = 8'h00;
    // E4: addi x31,x31,16      | executes, x31 now 0x60
    mem[228] = 8'h93; mem[229] = 8'h8F; mem[230] = 8'h0F; mem[231] = 8'h01;

    // ===== JAL / JALR =====
    // E8: jal x30,+8           | x30 = 0xEC, PC = 0xF0
    mem[232] = 8'h6F; mem[233] = 8'h0F; mem[234] = 8'h80; mem[235] = 8'h00;
    // EC: addi x31,x31,1       | poison, skipped
    mem[236] = 8'h93; mem[237] = 8'h8F; mem[238] = 8'h1F; mem[239] = 8'h00;
    // F0: auipc x24,0          | x24 = 0xF0
    mem[240] = 8'h17; mem[241] = 8'h0C; mem[242] = 8'h00; mem[243] = 8'h00;
    // F4: jalr x24,12(x24)     | x24 = 0xF8 (link), PC = 0xF0 + 12 = 0xFC
    mem[244] = 8'h67; mem[245] = 8'h0C; mem[246] = 8'hCC; mem[247] = 8'h00;
    // F8: addi x31,x31,1       | poison, skipped
    mem[248] = 8'h93; mem[249] = 8'h8F; mem[250] = 8'h1F; mem[251] = 8'h00;
    // FC: addi x11,x11,0       | no change (x11 stays 0xFFFFFFFB)
    mem[252] = 8'h93; mem[253] = 8'h85; mem[254] = 8'h05; mem[255] = 8'h00;
    // 100: jal x0,0            | halt, infinite loop at 0x100
    mem[256] = 8'h6F; mem[257] = 8'h00; mem[258] = 8'h00; mem[259] = 8'h00;



        
    end
    end
           
endmodule

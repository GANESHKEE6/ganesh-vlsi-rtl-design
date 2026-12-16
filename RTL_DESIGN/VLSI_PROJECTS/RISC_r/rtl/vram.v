`timescale 1ns / 1ps
// 4096 x 8 simple dual-port text RAM (infers block RAM). Port A: CPU write. Port B: video read.
// Character (row,col) lives at byte offset row*128 + col  (80 columns used, 30 rows).
module vram(
    input        clk,
    input        we,
    input [11:0] waddr,
    input [7:0]  wdata,
    input [11:0] raddr,
    output reg [7:0] rdata
);
    reg [7:0] mem [0:4095];
    integer i;
    initial for (i = 0; i < 4096; i = i + 1) mem[i] = 8'h20;   // spaces
    always @(posedge clk) begin
        if (we) mem[waddr] <= wdata;
        rdata <= mem[raddr];
    end
endmodule

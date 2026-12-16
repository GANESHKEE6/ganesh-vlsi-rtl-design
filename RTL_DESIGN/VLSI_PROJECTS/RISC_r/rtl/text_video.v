`timescale 1ns / 1ps
// 640x480 @ ~60 Hz text-mode video generator (80x30 characters, 8x16 font).
// Needs a 25 MHz pixel clock. Pipeline: counters -> VRAM -> font ROM -> colour -> output.
module text_video(
    input         clk,
    input  [5:0]  color,          // {bg[2:0], fg[2:0]}, each {R,G,B}
    output [11:0] vram_raddr,
    input  [7:0]  vram_rdata,     // valid 1 clock after vram_raddr
    output [10:0] font_addr,
    input  [7:0]  font_data,      // valid 1 clock after font_addr
    output reg [7:0] r, g, b,
    output reg    hs, vs, de,
    output reg    frame_tick      // 1-clock pulse once per frame (start of vertical blank)
);
    reg [9:0] x = 0, y = 0;
    always @(posedge clk) begin
        if (x == 10'd799) begin
            x <= 0;
            y <= (y == 10'd524) ? 10'd0 : y + 10'd1;
        end else
            x <= x + 10'd1;
    end

    wire act   = (x < 10'd640) && (y < 10'd480);
    wire hsync = ~((x >= 10'd656) && (x < 10'd752));   // negative polarity
    wire vsync = ~((y >= 10'd490) && (y < 10'd492));   // negative polarity

    assign vram_raddr = {y[8:4], x[9:3]};

    // stage 1 (aligned with VRAM output)
    reg [2:0] x1; reg [3:0] y1; reg de1, hs1, vs1;
    always @(posedge clk) begin
        x1 <= x[2:0]; y1 <= y[3:0];
        de1 <= act; hs1 <= hsync; vs1 <= vsync;
        frame_tick <= (x == 10'd0) && (y == 10'd480);
    end
    assign font_addr = {vram_rdata[6:0], y1};

    // stage 2 (aligned with font ROM output)
    reg [2:0] x2; reg de2, hs2, vs2;
    always @(posedge clk) begin
        x2 <= x1; de2 <= de1; hs2 <= hs1; vs2 <= vs1;
    end

    // stage 3: pick pixel, apply colours
    wire pix = font_data[3'd7 - x2];
    wire [2:0] c = pix ? color[2:0] : color[5:3];
    always @(posedge clk) begin
        de <= de2; hs <= hs2; vs <= vs2;
        r  <= (de2 && c[2]) ? 8'hFF : 8'h00;
        g  <= (de2 && c[1]) ? 8'hFF : 8'h00;
        b  <= (de2 && c[0]) ? 8'hFF : 8'h00;
    end
endmodule

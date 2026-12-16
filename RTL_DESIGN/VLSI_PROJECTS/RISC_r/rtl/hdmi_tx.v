`timescale 1ns / 1ps
// DVI/HDMI transmitter (video only): 3 TMDS data channels + clock channel.
// ch0 = blue (+hsync/vsync), ch1 = green, ch2 = red.
module hdmi_tx(
    input        clk_pix,
    input        clk_5x,
    input        rst,
    input  [7:0] r, g, b,
    input        hs, vs, de,
    output [2:0] tmds_data_p,
    output [2:0] tmds_data_n,
    output       tmds_clk_p,
    output       tmds_clk_n
);
    wire [9:0] t0, t1, t2;
    tmds_encoder enc0(.clk(clk_pix), .d(b), .c0(hs),   .c1(vs),   .de(de), .q(t0));
    tmds_encoder enc1(.clk(clk_pix), .d(g), .c0(1'b0), .c1(1'b0), .de(de), .q(t1));
    tmds_encoder enc2(.clk(clk_pix), .d(r), .c0(1'b0), .c1(1'b0), .de(de), .q(t2));

    oserdes_10to1 ser0(.clk_pix(clk_pix), .clk_5x(clk_5x), .rst(rst), .d(t0), .tmds_p(tmds_data_p[0]), .tmds_n(tmds_data_n[0]));
    oserdes_10to1 ser1(.clk_pix(clk_pix), .clk_5x(clk_5x), .rst(rst), .d(t1), .tmds_p(tmds_data_p[1]), .tmds_n(tmds_data_n[1]));
    oserdes_10to1 ser2(.clk_pix(clk_pix), .clk_5x(clk_5x), .rst(rst), .d(t2), .tmds_p(tmds_data_p[2]), .tmds_n(tmds_data_n[2]));
    oserdes_10to1 serc(.clk_pix(clk_pix), .clk_5x(clk_5x), .rst(rst), .d(10'b0000011111), .tmds_p(tmds_clk_p), .tmds_n(tmds_clk_n));
endmodule

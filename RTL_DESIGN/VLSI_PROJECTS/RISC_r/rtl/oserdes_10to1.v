`timescale 1ns / 1ps
// 10:1 serialiser to a TMDS differential pair using a master/slave OSERDESE2 pair.
// clk_pix = word clock (25 MHz), clk_5x = 5x clock (125 MHz, DDR -> 10x bit rate). LSB first.
module oserdes_10to1(
    input        clk_pix,
    input        clk_5x,
    input        rst,
    input  [9:0] d,
    output       tmds_p,
    output       tmds_n
);
`ifdef SIM_NO_MMCM
    assign tmds_p = 1'b0;      // video is checked at the pixel level in simulation
    assign tmds_n = 1'b1;
`else
    wire oq, sh1, sh2;
    OSERDESE2 #(
        .DATA_RATE_OQ("DDR"), .DATA_RATE_TQ("SDR"), .DATA_WIDTH(10),
        .SERDES_MODE("MASTER"), .TRISTATE_WIDTH(1),
        .INIT_OQ(1'b0), .INIT_TQ(1'b0), .SRVAL_OQ(1'b0), .SRVAL_TQ(1'b0)
    ) u_master (
        .OQ(oq), .OFB(), .TQ(), .TFB(), .SHIFTOUT1(), .SHIFTOUT2(), .TBYTEOUT(),
        .CLK(clk_5x), .CLKDIV(clk_pix),
        .D1(d[0]), .D2(d[1]), .D3(d[2]), .D4(d[3]),
        .D5(d[4]), .D6(d[5]), .D7(d[6]), .D8(d[7]),
        .OCE(1'b1), .RST(rst),
        .SHIFTIN1(sh1), .SHIFTIN2(sh2),
        .T1(1'b0), .T2(1'b0), .T3(1'b0), .T4(1'b0), .TBYTEIN(1'b0), .TCE(1'b0)
    );
    OSERDESE2 #(
        .DATA_RATE_OQ("DDR"), .DATA_RATE_TQ("SDR"), .DATA_WIDTH(10),
        .SERDES_MODE("SLAVE"), .TRISTATE_WIDTH(1),
        .INIT_OQ(1'b0), .INIT_TQ(1'b0), .SRVAL_OQ(1'b0), .SRVAL_TQ(1'b0)
    ) u_slave (
        .OQ(), .OFB(), .TQ(), .TFB(), .SHIFTOUT1(sh1), .SHIFTOUT2(sh2), .TBYTEOUT(),
        .CLK(clk_5x), .CLKDIV(clk_pix),
        .D1(1'b0), .D2(1'b0), .D3(d[8]), .D4(d[9]),
        .D5(1'b0), .D6(1'b0), .D7(1'b0), .D8(1'b0),
        .OCE(1'b1), .RST(rst),
        .SHIFTIN1(1'b0), .SHIFTIN2(1'b0),
        .T1(1'b0), .T2(1'b0), .T3(1'b0), .T4(1'b0), .TBYTEIN(1'b0), .TCE(1'b0)
    );
    OBUFDS #(.IOSTANDARD("TMDS_33")) u_obuf (.I(oq), .O(tmds_p), .OB(tmds_n));
`endif
endmodule

`timescale 1ns / 1ps
// -----------------------------------------------------------------------------
// pynq_riscv_top : minimal computer on the PYNQ-Z2
//   RV32I single-cycle CPU (25 MHz) + ROM + RAM + I/O + 80x30 text screen over HDMI
//
// Memory map (byte addresses)
//   0x0000_0000.. instruction ROM (separate instruction bus)
//   0x0000_8000.. data RAM, 4 KB (address bits [11:2] used; stack top = 0x9000)
//   0x1000_0000  LED    (R/W) bits[3:0]
//   0x1000_0004  BTN    (R)   bit n = BTNn (synchronised)
//   0x1000_0008  CYCLE  (R)   free-running counter, CPU clock
//   0x1000_000C  COLOR  (R/W) {bg[2:0], fg[2:0]}, each {R,G,B}
//   0x1000_0010  FRAME  (R)   video frame counter (60 Hz)
//   0x3000_0000  TEXT VRAM (write bytes with sb): char at row*128 + col, 80 x 30
// The ARM (PS) can overwrite the program at run time through ps_loader (see ps_loader.v).
// BTN0 = CPU reset.  Define SIM_NO_MMCM for plain RTL simulation.
// -----------------------------------------------------------------------------
module pynq_riscv_top(
    input        sysclk,              // 125 MHz, H16
    input  [3:0] btn,
    output [3:0] led,
    output       hdmi_tx_clk_p,
    output       hdmi_tx_clk_n,
    output [2:0] hdmi_tx_data_p,
    output [2:0] hdmi_tx_data_n,
    // ---- PS (ARM) loader interface, from AXI GPIO blocks (asynchronous to cpu_clk) ----
    input        ps_clk,
    input  [31:0] ps_ctl,
    input  [31:0] ps_data,
    output [31:0] ps_status
);
    // ------------------------------------------------------------ clocking
    wire cpu_clk;      // 25 MHz: CPU and pixel clock (same domain, no CDC)
    wire clk_5x;       // 125 MHz: TMDS serialiser DDR clock
    wire locked;
`ifdef SIM_NO_MMCM
    assign cpu_clk = sysclk;
    assign clk_5x  = 1'b0;
    assign locked  = 1'b1;
`else
    wire clk_fb, clk_fb_buf, clk_25_raw, clk_125_raw;
    MMCME2_BASE #(
        .CLKIN1_PERIOD   (8.000),
        .DIVCLK_DIVIDE   (1),
        .CLKFBOUT_MULT_F (8.000),     // VCO 1000 MHz
        .CLKOUT0_DIVIDE_F(40.000),    // 25 MHz
        .CLKOUT1_DIVIDE  (8)          // 125 MHz
    ) u_mmcm (
        .CLKIN1(sysclk), .CLKFBIN(clk_fb_buf), .CLKFBOUT(clk_fb),
        .CLKOUT0(clk_25_raw), .CLKOUT1(clk_125_raw),
        .LOCKED(locked), .PWRDWN(1'b0), .RST(1'b0)
    );
    BUFG u_fb_bufg  (.I(clk_fb),      .O(clk_fb_buf));
    BUFG u_cpu_bufg (.I(clk_25_raw),  .O(cpu_clk));
    BUFG u_5x_bufg  (.I(clk_125_raw), .O(clk_5x));
`endif

    // ------------------------------------------------------------ PS loader
    wire        ld_hold, ld_imem_we, ld_dram_we, ld_ack;
    wire [9:0]  ld_waddr;
    wire [31:0] ld_wdata;
    ps_loader LDR(
        .clk(cpu_clk), .ctl(ps_ctl), .data(ps_data),
        .imem_we(ld_imem_we), .dram_we(ld_dram_we),
        .waddr(ld_waddr), .wdata(ld_wdata), .hold(ld_hold), .ack(ld_ack)
    );
    // acknowledge back into the PS clock domain
    (* ASYNC_REG = "TRUE" *) reg ack_s1 = 1'b0, ack_s2 = 1'b0;
    always @(posedge ps_clk) begin ack_s1 <= ld_ack; ack_s2 <= ack_s1; end
    assign ps_status = {16'hB1D5, 15'b0, ack_s2};

    // ------------------------------------------------------- reset / inputs
    reg [3:0] btn_s1 = 4'b0, btn_s2 = 4'b0;
    reg [3:0] rst_cnt = 4'd0;
    reg       reset = 1'b1;
    reg [3:0] vrst_cnt = 4'd0;
    reg       vid_rst = 1'b1;           // serialiser reset (not affected by BTN0)

    always @(posedge cpu_clk) begin
        btn_s1 <= btn;
        btn_s2 <= btn_s1;
        if (!locked || btn_s2[0] || ld_hold) begin
            rst_cnt <= 4'd0;  reset <= 1'b1;
        end else if (rst_cnt != 4'hF) begin
            rst_cnt <= rst_cnt + 4'd1;  reset <= 1'b1;
        end else
            reset <= 1'b0;

        if (!locked) begin
            vrst_cnt <= 4'd0;  vid_rst <= 1'b1;
        end else if (vrst_cnt != 4'hF) begin
            vrst_cnt <= vrst_cnt + 4'd1;  vid_rst <= 1'b1;
        end else
            vid_rst <= 1'b0;
    end

    // ------------------------------------------------------------------ CPU
    wire [31:0] pc, instr, dm_addr, dm_wdata, dm_rdata;
    wire [2:0]  dm_funct3;
    wire        dm_lw, dm_sw;

    rv32i_core_io CPU(
        .clk(cpu_clk), .reset(reset),
        .pc(pc), .instr(instr),
        .dm_addr(dm_addr), .dm_wdata(dm_wdata), .dm_funct3(dm_funct3),
        .dm_lw(dm_lw), .dm_sw(dm_sw), .dm_rdata(dm_rdata)
    );

    imem_ram IROM(.clk(cpu_clk), .pc(pc), .instr(instr),
                  .we(ld_imem_we), .waddr(ld_waddr), .wdata(ld_wdata));

    // -------------------------------------------------------- address decode
    wire sel_ram  = (dm_addr[31:28] == 4'h0);
    wire sel_io   = (dm_addr[31:28] == 4'h1);
    wire sel_vram = (dm_addr[31:28] == 4'h3);

    wire [31:0] ram_rdata;
    data_ram DRAM(
        .clk(cpu_clk), .reset(reset),
        .lw_control(dm_lw & sel_ram), .sw_control(dm_sw & sel_ram),
        .funct3(dm_funct3), .dm_addr(dm_addr), .d_in(dm_wdata),
        .data_to_reg(ram_rdata),
        .ld_we(ld_dram_we), .ld_addr(ld_waddr), .ld_data(ld_wdata)
    );

    // ------------------------------------------------------------ I/O regs
    reg  [3:0]  led_reg   = 4'b0;
    reg  [31:0] cycle_cnt = 32'b0;
    reg  [5:0]  color_reg = 6'b001_111;      // white on blue
    reg  [31:0] frame_cnt = 32'b0;
    wire        frame_tick;
    wire        io_we = dm_sw & sel_io & (dm_funct3 == 3'b010);   // sw only

    always @(posedge cpu_clk) begin
        if (frame_tick) frame_cnt <= frame_cnt + 32'd1;
        if (reset) begin
            led_reg <= 4'b0;  cycle_cnt <= 32'b0;  color_reg <= 6'b001_111;
        end else begin
            cycle_cnt <= cycle_cnt + 32'd1;
            if (io_we) case (dm_addr[4:2])
                3'd0: led_reg   <= dm_wdata[3:0];
                3'd3: color_reg <= dm_wdata[5:0];
                default: ;
            endcase
        end
    end

    reg [31:0] io_rdata;
    always @(*) case (dm_addr[4:2])
        3'd0:    io_rdata = {28'b0, led_reg};
        3'd1:    io_rdata = {28'b0, btn_s2};
        3'd2:    io_rdata = cycle_cnt;
        3'd3:    io_rdata = {26'b0, color_reg};
        3'd4:    io_rdata = frame_cnt;
        default: io_rdata = 32'b0;
    endcase

    assign dm_rdata = sel_io ? io_rdata : ram_rdata;
    assign led      = led_reg;

    // ----------------------------------------------------------- text video
    wire [11:0] vram_raddr;
    wire [7:0]  vram_rdata;
    wire [10:0] font_addr;
    wire [7:0]  font_data;
    wire [7:0]  vr, vg, vb;
    wire        vhs, vvs, vde;

    vram TEXTRAM(
        .clk(cpu_clk),
        .we(dm_sw & sel_vram & ~reset & (dm_funct3 == 3'b000)),   // sb only
        .waddr(dm_addr[11:0]), .wdata(dm_wdata[7:0]),
        .raddr(vram_raddr), .rdata(vram_rdata)
    );
    font_rom FONT(.clk(cpu_clk), .addr(font_addr), .data(font_data));

    text_video TV(
        .clk(cpu_clk), .color(color_reg),
        .vram_raddr(vram_raddr), .vram_rdata(vram_rdata),
        .font_addr(font_addr), .font_data(font_data),
        .r(vr), .g(vg), .b(vb), .hs(vhs), .vs(vvs), .de(vde),
        .frame_tick(frame_tick)
    );

    hdmi_tx HDMI(
        .clk_pix(cpu_clk), .clk_5x(clk_5x), .rst(vid_rst),
        .r(vr), .g(vg), .b(vb), .hs(vhs), .vs(vvs), .de(vde),
        .tmds_data_p(hdmi_tx_data_p), .tmds_data_n(hdmi_tx_data_n),
        .tmds_clk_p(hdmi_tx_clk_p),  .tmds_clk_n(hdmi_tx_clk_n)
    );
endmodule

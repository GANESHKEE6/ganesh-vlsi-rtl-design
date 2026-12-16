`timescale 1ns / 1ps
// End-to-end test of run-time program loading.
//  1. The default demo (in the bitstream) starts running.
//  2. After one video frame a "PS" model loads hello.c into instruction + data memory exactly like
//     rv_run.py does (data word, toggle request, wait for acknowledge) and releases the CPU.
//  3. One complete video frame is dumped to frame.ppm.
// Compile with -DSIM_NO_MMCM -DDUMP_AFTER=<n>.  Needs imem.hex / dmem.hex (see run_sim.sh).
module loader_tb;
    reg  sysclk = 0, ps_clk = 0;
    reg  [3:0] btn = 4'b0000;
    wire [3:0] led;
    wire hclk_p, hclk_n;
    wire [2:0] hd_p, hd_n;
    reg  [31:0] ps_ctl = 0, ps_data = 0;
    wire [31:0] ps_status;
    always #4 sysclk = ~sysclk;        // 125 MHz (CPU clock in simulation)
    always #5 ps_clk = ~ps_clk;        // 100 MHz, asynchronous to the CPU clock

    pynq_riscv_top DUT(.sysclk(sysclk), .btn(btn), .led(led),
        .hdmi_tx_clk_p(hclk_p), .hdmi_tx_clk_n(hclk_n),
        .hdmi_tx_data_p(hd_p), .hdmi_tx_data_n(hd_n),
        .ps_clk(ps_clk), .ps_ctl(ps_ctl), .ps_data(ps_data), .ps_status(ps_status));

    reg [31:0] imem_w [0:1023];
    reg [31:0] dmem_w [0:1023];
    reg tog = 0, hold = 0;
    integer i, frames = 0, loaded = 0;

    task ps_write(input target, input [9:0] addr, input [31:0] val);
        begin
            @(posedge ps_clk); ps_data = val;
            @(posedge ps_clk); @(posedge ps_clk);
            tog = ~tog;
            ps_ctl = {tog, target, hold, 19'b0, addr};
            while (ps_status[0] !== tog) @(posedge ps_clk);
        end
    endtask

    always @(posedge sysclk) if (DUT.frame_tick) frames = frames + 1;

    initial begin
        $readmemh("imem.hex", imem_w);
        $readmemh("dmem.hex", dmem_w);
        wait (frames == 1);
        #1000;
        // hold CPU in reset
        @(posedge ps_clk); hold = 1; ps_ctl = {tog, 1'b0, hold, 29'b0};
        repeat (20) @(posedge ps_clk);
        if (ps_status[31:16] !== 16'hB1D5) $display(" FAIL: status magic %h", ps_status[31:16]);
        for (i = 0; i < 1024; i = i + 1) ps_write(1'b0, i[9:0], imem_w[i]);
        for (i = 0; i < 1024; i = i + 1) ps_write(1'b1, i[9:0], dmem_w[i]);
        // release CPU
        @(posedge ps_clk); hold = 0; ps_ctl = {tog, 1'b0, hold, 29'b0};
        loaded = 1;
        $display("program loaded at frame %0d", frames);
    end

    // ---- frame dump (same scheme as before) ----
    integer fd, px = 0, state = 0;
    always @(posedge sysclk) begin
        if (DUT.frame_tick && frames == `DUMP_AFTER && state == 0 && loaded) state = 1;
        if (state == 1 && DUT.vde) begin
            fd = $fopen("frame.ppm", "wb");
            $fwrite(fd, "P6\n640 480\n255\n");
            state = 2;
        end
        if (state == 2 && DUT.vde) begin
            $fwrite(fd, "%c%c%c", DUT.vr, DUT.vg, DUT.vb);
            px = px + 1;
            if (px == 640*480) begin
                $fclose(fd); state = 3;
                $display("frame dumped (frames=%0d)", frames);
                $finish;
            end
        end
    end
    initial begin #600000000; $display("TIMEOUT"); $finish; end
endmodule

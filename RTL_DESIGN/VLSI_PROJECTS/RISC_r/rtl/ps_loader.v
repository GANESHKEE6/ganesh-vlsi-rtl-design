`timescale 1ns / 1ps
// -----------------------------------------------------------------------------
// ps_loader : lets the ARM (PS) write the CPU's instruction memory and data RAM and
// hold the CPU in reset.  Controlled through two 32-bit AXI GPIO registers.
//
//   ctl  [31]    request toggle (flip it to start a write)
//        [30]    target: 0 = instruction memory, 1 = data RAM
//        [29]    hold CPU in reset
//        [9:0]   word address
//   data [31:0]  word to write            (written BEFORE the ctl toggle)
//   status       bit0 = acknowledge toggle (equals ctl[31] when the write is done)
//                [31:16] = 0xB1D5 magic
//
// The PS clock and the CPU clock are asynchronous: every control bit is
// double-registered in the CPU clock domain, and the write is performed only a few clocks
// after the toggle was seen, when all bits are stable.
// -----------------------------------------------------------------------------
module ps_loader(
    input         clk,              // CPU clock
    input  [31:0] ctl,              // from PS (asynchronous)
    input  [31:0] data,             // from PS (asynchronous)
    output reg    imem_we = 1'b0,
    output reg    dram_we = 1'b0,
    output reg [9:0]  waddr = 10'b0,
    output reg [31:0] wdata = 32'b0,
    output        hold,
    output reg    ack = 1'b0        // CPU domain
);
    (* ASYNC_REG = "TRUE" *) reg [31:0] ctl_s1 = 0, ctl_s2 = 0;
    (* ASYNC_REG = "TRUE" *) reg [31:0] data_s1 = 0, data_s2 = 0;
    always @(posedge clk) begin
        ctl_s1  <= ctl;   ctl_s2  <= ctl_s1;
        data_s1 <= data;  data_s2 <= data_s1;
    end
    assign hold = ctl_s2[29];

    reg       last_req = 1'b0, busy = 1'b0;
    reg [2:0] dly = 3'd0;
    always @(posedge clk) begin
        imem_we <= 1'b0;
        dram_we <= 1'b0;
        if (!busy) begin
            if (ctl_s2[31] != last_req) begin busy <= 1'b1; dly <= 3'd5; end
        end else if (dly != 3'd0) begin
            dly <= dly - 3'd1;
        end else begin
            waddr   <= ctl_s2[9:0];
            wdata   <= data_s2;
            imem_we <= ~ctl_s2[30];
            dram_we <=  ctl_s2[30];
            last_req <= ctl_s2[31];
            ack      <= ctl_s2[31];
            busy     <= 1'b0;
        end
    end
endmodule

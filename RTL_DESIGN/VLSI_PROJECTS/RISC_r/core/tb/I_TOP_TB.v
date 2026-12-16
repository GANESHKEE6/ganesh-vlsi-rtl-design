`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/20/2026 10:59:01 PM
// Design Name: 
// Module Name: I_TOP_TB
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


module r_type_top_tb;
    reg clk;
    reg reset;
    integer error;

    r_type_top DUT (
        .clk(clk),
        .reset(reset)
    );

    // clock generation : 10 ns period
    always #5 clk = ~clk;

    // register check task
    task register_check;
        input integer reg_num;
        input [31:0] actual;
        input [31:0] expected;
        begin
            if (actual !== expected) begin
                $display(" FAIL : x%0d | EXPECTED : %h | GOT : %h ", reg_num, expected, actual);
                error = error + 1;
            end
            else begin
                $display(" PASS : x%0d | EXPECTED : %h | GOT : %h ", reg_num, expected, actual);
            end
        end
    endtask

    // data memory word check task
    task dmem_check;
        input integer word_num;
        input [31:0] actual;
        input [31:0] expected;
        begin
            if (actual !== expected) begin
                $display(" FAIL : dmem[%0d] | EXPECTED : %h | GOT : %h ", word_num, expected, actual);
                error = error + 1;
            end
            else begin
                $display(" PASS : dmem[%0d] | EXPECTED : %h | GOT : %h ", word_num, expected, actual);
            end
        end
    endtask

    initial begin
        clk   = 0;
        reset = 1;
        error = 0;

        // hold reset for a few clock edges (instruction memory loads during reset)
        #20;
        reset = 0;

        // program is ~65 instructions then halts in a loop at 0x100; 1000 ns is plenty
        #1000;

        $display("++++++++++++++++++++++++++++++++++++++++++");
        $display("-----SELF - CHECKING - RV32I TESTBENCH----");
        $display("++++++++++++++++++++++++++++++++++++++++++");

        // halt loop reached?
        if (DUT.pc !== 32'h0000_0100) begin
            $display(" FAIL : PC | EXPECTED : 00000100 | GOT : %h ", DUT.pc);
            error = error + 1;
        end
        else
            $display(" PASS : PC | EXPECTED : 00000100 | GOT : %h ", DUT.pc);

        // x0 must stay zero (addi x0,x0,5 is ignored)
        register_check(0,  DUT.DPU.RFU.mem[0],  32'h00000000);

        // setup
        register_check(1,  DUT.DPU.RFU.mem[1],  32'hFFFFFFF8);
        register_check(2,  DUT.DPU.RFU.mem[2],  32'h00000003);

        // R-type
        register_check(3,  DUT.DPU.RFU.mem[3],  32'hFFFFFFFB); // add
        register_check(4,  DUT.DPU.RFU.mem[4],  32'hFFFFFFF5); // sub
        register_check(5,  DUT.DPU.RFU.mem[5],  32'hFFFFFFC0); // sll
        register_check(6,  DUT.DPU.RFU.mem[6],  32'h00000001); // slt
        register_check(7,  DUT.DPU.RFU.mem[7],  32'h00000000); // sltu
        register_check(8,  DUT.DPU.RFU.mem[8],  32'hFFFFFFFB); // xor
        register_check(9,  DUT.DPU.RFU.mem[9],  32'h1FFFFFFF); // srl
        register_check(10, DUT.DPU.RFU.mem[10], 32'hFFFFFFFF); // sra
        register_check(11, DUT.DPU.RFU.mem[11], 32'hFFFFFFFB); // or
        register_check(12, DUT.DPU.RFU.mem[12], 32'h00000000); // and

        // I-type ALU
        register_check(13, DUT.DPU.RFU.mem[13], 32'h0000005C); // addi
        register_check(14, DUT.DPU.RFU.mem[14], 32'h00000001); // slti
        register_check(15, DUT.DPU.RFU.mem[15], 32'h00000001); // sltiu
        register_check(16, DUT.DPU.RFU.mem[16], 32'hFFFFFFF7); // xori
        register_check(17, DUT.DPU.RFU.mem[17], 32'h00000073); // ori
        register_check(18, DUT.DPU.RFU.mem[18], 32'h000000F8); // andi
        register_check(19, DUT.DPU.RFU.mem[19], 32'h00000030); // slli
        register_check(20, DUT.DPU.RFU.mem[20], 32'h0FFFFFFF); // srli
        register_check(21, DUT.DPU.RFU.mem[21], 32'hFFFFFFFF); // srai

        // U-type
        register_check(22, DUT.DPU.RFU.mem[22], 32'hABCDE000); // lui
        register_check(23, DUT.DPU.RFU.mem[23], 32'h0000105C); // auipc

        // loads (x24 is reused by auipc/jalr at the end -> final value 0xF8)
        register_check(24, DUT.DPU.RFU.mem[24], 32'h000000F8);
        register_check(25, DUT.DPU.RFU.mem[25], 32'hFEDC8885); // lw
        register_check(26, DUT.DPU.RFU.mem[26], 32'hFFFFFF85); // lb
        register_check(27, DUT.DPU.RFU.mem[27], 32'h00000085); // lbu
        register_check(28, DUT.DPU.RFU.mem[28], 32'hFFFF8885); // lh
        register_check(29, DUT.DPU.RFU.mem[29], 32'h00008885); // lhu

        // jal link, and branch result (taken branches skip the poison addi; 6 not-taken branches add 0x10 each = 0x60)
        register_check(30, DUT.DPU.RFU.mem[30], 32'h000000EC); // jal link
        register_check(31, DUT.DPU.RFU.mem[31], 32'h00000060); // branch test

        // data memory (stores)
        dmem_check(4, DUT.DPU.DMU.mem[4], 32'hFEDC8885); // sw at addr 16
        dmem_check(5, DUT.DPU.DMU.mem[5], 32'h00000085); // sb at addr 20
        dmem_check(6, DUT.DPU.DMU.mem[6], 32'h00008885); // sh at addr 24

        $display("");
        $display("================================");
        if (error == 0)
            $display("ALL TESTS PASSED!");
        else
            $display("TESTS FAILED: %0d errors", error);
        $display("================================");
        $finish;
    end

endmodule


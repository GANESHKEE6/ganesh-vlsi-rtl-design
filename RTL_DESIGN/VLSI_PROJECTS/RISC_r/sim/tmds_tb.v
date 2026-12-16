`timescale 1ns / 1ps
// Checks the TMDS encoder: every byte decodes back correctly, control tokens are right,
// and the running DC imbalance stays bounded.
module tmds_tb;
    reg clk = 0; always #5 clk = ~clk;
    reg [7:0] d = 0; reg c0 = 0, c1 = 0, de = 1;
    wire [9:0] q;
    tmds_encoder dut(.clk(clk), .d(d), .c0(c0), .c1(c1), .de(de), .q(q));

    function [7:0] decode(input [9:0] t);
        reg [7:0] D; reg [7:0] o; integer i;
        begin
            D = t[9] ? ~t[7:0] : t[7:0];
            o[0] = D[0];
            for (i = 1; i < 8; i = i + 1)
                o[i] = t[8] ? (D[i] ^ D[i-1]) : ~(D[i] ^ D[i-1]);
            decode = o;
        end
    endfunction

    integer errors = 0, n, ones, k, bal, maxbal = 0;
    reg [7:0] exp1, exp2;
    initial begin
        // random data stream with pipeline of 1 (q appears one clock after d)
        exp1 = 0; exp2 = 0; bal = 0;
        for (n = 0; n < 20000; n = n + 1) begin
            @(negedge clk);
            // check what the encoder produced for the previous input
            if (n > 2) begin
                if (decode(q) !== exp1) begin
                    errors = errors + 1;
                    if (errors < 5) $display(" FAIL: in %h out %b decode %h", exp1, q, decode(q));
                end
                ones = 0; for (k = 0; k < 10; k = k + 1) ones = ones + q[k];
                bal = bal + (2*ones - 10);
                if (bal > maxbal) maxbal = bal; if (-bal > maxbal) maxbal = -bal;
            end
            d = (n < 256) ? n[7:0] : $random;
            exp1 = d;
        end
        $display("data check: %0d errors, max running imbalance = %0d bits", errors, maxbal);
        if (maxbal > 12) errors = errors + 1;

        // control tokens
        de = 0;
        c1 = 0; c0 = 0; @(negedge clk); @(negedge clk); if (q !== 10'b1101010100) errors = errors + 1;
        c1 = 0; c0 = 1; @(negedge clk); @(negedge clk); if (q !== 10'b0010101011) errors = errors + 1;
        c1 = 1; c0 = 0; @(negedge clk); @(negedge clk); if (q !== 10'b0101010100) errors = errors + 1;
        c1 = 1; c0 = 1; @(negedge clk); @(negedge clk); if (q !== 10'b1010101011) errors = errors + 1;
        $display("control tokens checked");
        if (errors == 0) $display("ALL TESTS PASSED!"); else $display("TESTS FAILED: %0d errors", errors);
        $finish;
    end
endmodule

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
    reg clk ; 
    reg reset ;
    integer error ; 
    integer i ;
    
    r_type_top DUT(
        .clk(clk),
        .reset(reset)
         );
         
    // genrating clock 
    always #5 clk = ~ clk ; 
    
    // register check task 
    
    task register_check ;
        input integer reg_num ; 
        input [ 31 : 0 ] actual ; 
        input [ 31 : 0 ] expected ; 
        
    begin 
    
    if ( actual !== expected ) 
    begin 
        $display(" FAIL : x%0d | EXPECTED : %h | GOT : %h ", reg_num , expected , actual ) ;
        error = error + 1 ;
    end 
    
    else 
    begin  
        $display(" PASS : x%0d | EXPECTED : %h | GOT : %h " , reg_num , expected , actual ) ;
    end 
    end 
    endtask 
    
    // testing 
    
    initial 
    begin 
    
    clk = 0 ; 
    reset = 1 ; 
    error = 0 ; 
    
    // reset 
    #20 ; 
    reset = 0 ; 
    
    #300 ; 
    
    $display("++++++++++++++++++++++++++++++++++++++++++");
    $display("-----SELF - CHECKING - RV32I TESTBENCH----");
    $display("++++++++++++++++++++++++++++++++++++++++++"); 
    
    register_check(1, DUT.DPU.RFU.mem[1], 32'd5);
    register_check(2, DUT.DPU.RFU.mem[2], 32'd6);

    // R-type instructions
    register_check(3, DUT.DPU.RFU.mem[3], 32'd11);
    register_check(4, DUT.DPU.RFU.mem[4], 32'd1);
    register_check(5, DUT.DPU.RFU.mem[5], 32'd4);
    register_check(6, DUT.DPU.RFU.mem[6], 32'd7);
    register_check(7, DUT.DPU.RFU.mem[7], 32'd3);

    // I-type instructions
    register_check(8,  DUT.DPU.RFU.mem[8],  32'd15);
    register_check(9,  DUT.DPU.RFU.mem[9],  32'd1);
    register_check(10, DUT.DPU.RFU.mem[10], 32'd6);
    register_check(11, DUT.DPU.RFU.mem[11], 32'd13);
    register_check(12, DUT.DPU.RFU.mem[12], 32'd5);
    register_check(13, DUT.DPU.RFU.mem[13], 32'd1);
    register_check(0, DUT.DPU.DMU.mem[0],32'd13);
    register_check(0, DUT.DPU.DMU.mem[1],32'd5);
    register_check(0, DUT.DPU.DMU.mem[2],32'd1);
    register_check(0, DUT.DPU.DMU.mem[3],32'd4);
    
    
    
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

`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/22/2026 08:32:55 AM
// Design Name: 
// Module Name: data_memory_unit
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


module data_memory_unit(
    input clk,
    input reset,
    input lw_control,
    input sw_control,
    input [31:0] dm_addr,
    input [31:0] d_in,
    input [2:0] funct3,
    output reg [31:0] data_to_reg
);

    // 64 words, each 32 bits
    reg [31:0] mem [0:63];

    reg [31:0] word_data;
    reg [31:0] shift_data;

    integer i;

    // Initialize memory
    initial begin
        for(i = 0; i < 64; i = i + 1)
            mem[i] = 32'b0;
    end

    // ==================================
    // SYNCHRONOUS WRITE OPERATION
    // ==================================

    always @(posedge clk) begin

        if(!reset && sw_control) begin

            case(funct3)

                // Store byte
                3'b000: begin

                    case(dm_addr[1:0])

                        2'b00:
                            mem[dm_addr[7:2]][7:0]
                            <= d_in[7:0];

                        2'b01:
                            mem[dm_addr[7:2]][15:8]
                            <= d_in[7:0];

                        2'b10:
                            mem[dm_addr[7:2]][23:16]
                            <= d_in[7:0];

                        2'b11:
                            mem[dm_addr[7:2]][31:24]
                            <= d_in[7:0];

                    endcase
                end

                // Store half word
                3'b001: begin

                    case(dm_addr[1:0])

                        2'b00:
                            mem[dm_addr[7:2]][15:0]
                            <= d_in[15:0];

                        2'b10:
                            mem[dm_addr[7:2]][31:16]
                            <= d_in[15:0];

                        default: ;

                    endcase
                end

                // Store word
                3'b010: begin

                    if(dm_addr[1:0] == 2'b00)
                        mem[dm_addr[7:2]] <= d_in;

                end

                default: ;

            endcase
        end
    end

    // ==================================
    // COMBINATIONAL READ OPERATION
    // ==================================

    always @(*) begin

        data_to_reg = 32'b0;
        word_data = 32'b0;
        shift_data = 32'b0;

        if(!reset && lw_control) begin

            // Select memory word
            word_data = mem[dm_addr[7:2]];

            // Select appropriate byte/halfword
            shift_data = word_data >> (8 * dm_addr[1:0]);

            case(funct3)

                // LB
                3'b000:
                    data_to_reg =
                    {{24{shift_data[7]}}, shift_data[7:0]};

                // LH
                3'b001: begin

                    if(dm_addr[0] == 1'b0)
                        data_to_reg =
                        {{16{shift_data[15]}}, shift_data[15:0]};

                end

                // LW
                3'b010: begin

                    if(dm_addr[1:0] == 2'b00)
                        data_to_reg = word_data;

                end

                // LBU
                3'b100:
                    data_to_reg = {24'b0, shift_data[7:0]};

                // LHU
                3'b101:
                    data_to_reg = {16'b0, shift_data[15:0]};

                default:
                    data_to_reg = 32'b0;

            endcase
        end
    end

endmodule


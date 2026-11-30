`timescale 1ns / 1ps
module instruction_memory (
    input wire clk,
    input wire rst,
    input wire [31:0] addr,
    output wire [31:0] instruction
);
reg [31:0] rom [0:31];
    integer i;
initial begin
        for (i = 0; i<32; i = i + 1)
            rom[i] = 32'h00000013;
// ADDI x1, x0, 5
        rom[0] = 32'h00500093;
// ADDI x2, x0, 3
        rom[1] = 32'h00300113;
// ADD x3, x1, x2
        rom[2] = 32'h002081B3;
// SUB x4, x1, x2
        rom[3] = 32'h40208233;
    end
    assign instruction = rom[addr[6:2]];
endmodule
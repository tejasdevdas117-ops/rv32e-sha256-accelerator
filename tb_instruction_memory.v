
`timescale 1ns / 1ps

module tb_instruction_memory;

    reg [31:0] addr;
    wire [31:0] instruction;

    instruction_memory uut (
        .addr(addr),
        .instruction(instruction)
    );

    initial begin
        $dumpfile("instruction_memory.vcd");
        $dumpvars(0, tb_instruction_memory);

        addr = 32'd0;
        #10;
        $display("PC=%h Instruction=%h", addr, instruction);

        addr = 32'd4;
        #10;
        $display("PC=%h Instruction=%h", addr, instruction);

        addr = 32'd8;
        #10;
        $display("PC=%h Instruction=%h", addr, instruction);

        addr = 32'd12;
        #10;
        $display("PC=%h Instruction=%h", addr, instruction);

        #10;
        $finish;
    end

endmodule

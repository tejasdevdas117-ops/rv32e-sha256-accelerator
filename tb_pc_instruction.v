
`timescale 1ns / 1ps

module tb_pc_instruction;

    reg clk;
    reg rst_n;

    wire [31:0] pc;
    wire [31:0] pc_plus_4;
    wire [31:0] instruction;

    rv32e_pc_unit pc_unit (
        .clk(clk),
        .rst_n(rst_n),
        .branch_taken(1'b0),
        .is_jal(1'b0),
        .is_jalr(1'b0),
        .imm_b(32'b0),
        .imm_j(32'b0),
        .imm_i(32'b0),
        .rdata1(32'b0),
        .pc(pc),
        .pc_plus_4(pc_plus_4)
    );

    instruction_memory imem (
        .clk(clk),
        .rst(1'b0),
        .addr(pc),
        .instruction(instruction)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("pc_instruction.vcd");
        $dumpvars(0, tb_pc_instruction);

        rst_n = 0;
        #12;
        rst_n = 1;

        #60;
        $finish;
    end

    initial begin
        $monitor(
            "time=%0t PC=%h PC+4=%h instruction=%h",
            $time, pc, pc_plus_4, instruction
        );
    end

endmodule

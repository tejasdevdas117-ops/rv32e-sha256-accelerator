`timescale 1ns / 1ps

module control_unit (
    input  wire [31:0] instruction,
    output reg         reg_write,
    output reg         alu_src,
    output reg  [1:0]  alu_op
);
    wire [6:0] opcode = instruction[6:0];

    always @(*) begin
        reg_write = 1'b0;
        alu_src   = 1'b0;
        alu_op    = 2'b00;

        case (opcode)
            // I-Type (ADDI)
            7'b0010011: begin
                reg_write = 1'b1;
                alu_src   = 1'b1;
                alu_op    = 2'b00; // ADD operation in ALU
            end

            // R-Type (ADD, SUB, etc.)
            7'b0110011: begin
                reg_write = 1'b1;
                alu_src   = 1'b0;
                alu_op    = 2'b10; // Decoded by funct3/funct7 in alu_control
            end

            default: begin
                reg_write = 1'b0;
                alu_src   = 1'b0;
                alu_op    = 2'b00;
            end
        endcase
    end
endmodule
`timescale 1ns / 1ps

module alu_control (
    input  wire [1:0] alu_op,
    input  wire [2:0] funct3,
    input  wire [6:0] funct7,
    output reg  [2:0] alu_ctrl
);

    always @(*) begin
        case (alu_op)
            2'b00: alu_ctrl = 3'b000; // ADD (ADDI / address calculation)
            2'b01: alu_ctrl = 3'b001; // SUB (branch comparison)
            2'b10: begin              // R-type (ADD, SUB, logic)
                case (funct3)
                    3'b000:  alu_ctrl = (funct7 == 7'b0100000) ? 3'b001 : 3'b000; // SUB : ADD
                    3'b010:  alu_ctrl = 3'b101; // SLT
                    3'b100:  alu_ctrl = 3'b100; // XOR
                    3'b110:  alu_ctrl = 3'b011; // OR
                    3'b111:  alu_ctrl = 3'b010; // AND
                    3'b001:  alu_ctrl = 3'b110; // SLL
                    3'b101:  alu_ctrl = 3'b111; // SRL
                    default: alu_ctrl = 3'b000;
                endcase
            end
            default: alu_ctrl = 3'b000;
        endcase
    end

endmodule
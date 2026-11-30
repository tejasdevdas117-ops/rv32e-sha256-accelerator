`timescale 1ns / 1ps

module rv32e_cpu (
    input  wire        clk,
    input  wire        rst,

output wire [31:0] pc_out,
    output wire [31:0] instruction_out,
    output wire [31:0] alu_result_out,
    output wire [31:0] reg_wdata_out,
    output wire [4:0]  reg_waddr_out,
    output wire        reg_write_out
);

wire [31:0] pc;
    wire [31:0] next_pc;
    wire [31:0] instruction;

wire [1:0] alu_op;
    wire       alu_src;
    wire       reg_write;
    wire [2:0] alu_ctrl;

wire [4:0] rs1 = instruction[19:15];
    wire [4:0] rs2 = instruction[24:20];
    wire [4:0] rd  = instruction[11:7];

wire [31:0] rdata1;
    wire [31:0] rdata2;
    wire [31:0] wdata;

    wire [31:0] imm;

wire [31:0] alu_in2;
    wire [31:0] alu_result;
    wire        alu_zero;

// Next PC
    assign next_pc = pc + 32'd4;

// Program Counter
    rv32e_pc u_pc (
        .clk     (clk),
        .rst     (rst),
        .next_pc (next_pc),
        .pc      (pc)
    );

// Instruction Memory
    instruction_memory u_imem (
        .addr        (pc),
        .instruction (instruction)
    );

// Control Unit
    control_unit u_control (
        .instruction (instruction),
        .reg_write   (reg_write),
        .alu_src     (alu_src),
        .alu_op      (alu_op)
    );

// ALU Control
    alu_control u_alu_control (
        .alu_op   (alu_op),
        .funct3   (instruction[14:12]),
        .funct7   (instruction[31:25]),
        .alu_ctrl (alu_ctrl)
    );

// Immediate Generator
    imm_gen u_imm_gen (
        .instruction (instruction),
        .imm         (imm)
    );

// Register File
    register_file u_regfile (
        .clk    (clk),
        .rst    (rst),

.raddr1 (rs1[3:0]),
        .raddr2 (rs2[3:0]),
        .waddr  (rd[3:0]),

.wdata  (wdata),
        .we     (reg_write),

.rdata1 (rdata1),
        .rdata2 (rdata2)
    );

// ALU second input selection
    assign alu_in2 = (alu_src) ? imm : rdata2;

// Writeback path
    assign wdata = alu_result;

// ALU
    alu u_alu (
        .a        (rdata1),
        .b        (alu_in2),
        .alu_ctrl (alu_ctrl),
        .result   (alu_result),
        .zero     (alu_zero)
    );

// CPU outputs
    assign pc_out          = pc;
    assign instruction_out = instruction;
    assign alu_result_out  = alu_result;
    assign reg_wdata_out   = wdata;
    assign reg_waddr_out   = rd;
    assign reg_write_out   = reg_write;

endmodule
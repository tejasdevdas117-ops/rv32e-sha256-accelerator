
`timescale 1ns / 1ps

module register_file (
    input  wire        clk,
    input  wire        rst,

    input  wire [3:0]  raddr1,
    input  wire [3:0]  raddr2,
    input  wire [3:0]  waddr,

    input  wire [31:0] wdata,
    input  wire        we,

    output wire [31:0] rdata1,
    output wire [31:0] rdata2
);

    // 16 registers: x0 to x15
    reg [31:0] regs [0:15];

    integer i;

    // Synchronous reset and write
    always @(posedge clk) begin

        if (rst) begin
            for (i = 0; i < 16; i = i + 1) begin
                regs[i] <= 32'b0;
            end
        end

        else if (we && waddr != 4'd0) begin
            regs[waddr] <= wdata;
        end

    end

    // Asynchronous read
    assign rdata1 = (raddr1 == 4'd0)
                  ? 32'b0 : regs[raddr1];

    assign rdata2 = (raddr2 == 4'd0)
                  ? 32'b0 : regs[raddr2];

endmodule


`timescale 1ns / 1ps

module tb_rv32e_cpu;

    reg clk;
    reg rst;

    wire [31:0] pc;
    wire [31:0] instruction;
    wire [31:0] alu_result;
    wire [31:0] reg_wdata;
    wire [4:0]  reg_waddr;
    wire        reg_write;

    // CPU instantiation
    rv32e_cpu uut (
        .clk(clk),
        .rst(rst),
        .pc_out(pc),
        .instruction_out(instruction),
        .alu_result_out(alu_result),
        .reg_wdata_out(reg_wdata),
        .reg_waddr_out(reg_waddr),
        .reg_write_out(reg_write)
    );

    // 100 MHz clock
    always #5 clk = ~clk;

    initial begin

        $dumpfile("rv32e_cpu.vcd");
        $dumpvars(0, tb_rv32e_cpu);

        $display("\n===== RV32E CPU SIMULATION START =====");

        clk = 0;
        rst = 1;

        #20;
        @(negedge clk);
        rst = 0;

        $display("\nReset released.");

        // Observe execution
        repeat (10) begin
            @(posedge clk);
            #1;

            $display(
                "PC=%h | INST=%h | WE=%b | RD=x%0d | ALU=%0d",
                pc, instruction, reg_write,
                reg_waddr, alu_result
            );
        end

        // Register verification
        $display("\n===== REGISTER VERIFICATION =====");

        $display("x1 = %0d | Expected = 5",
                 uut.u_regfile.regs[1]);

        $display("x2 = %0d | Expected = 3",
                 uut.u_regfile.regs[2]);

        $display("x3 = %0d | Expected = 8",
                 uut.u_regfile.regs[3]);

        $display("x4 = %0d | Expected = 2",
                 uut.u_regfile.regs[4]);

        if (
            uut.u_regfile.regs[1] === 32'd5 &&
            uut.u_regfile.regs[2] === 32'd3 &&
            uut.u_regfile.regs[3] === 32'd8 &&
            uut.u_regfile.regs[4] === 32'd2
        ) begin

            $display("\nSUCCESS: ALL REGISTERS VERIFIED!");

        end else begin

            $display("\nERROR: REGISTER VERIFICATION FAILED!");

            $fatal(1);

        end

        $display("\n===== SIMULATION FINISHED =====");

        $finish;

    end

endmodule

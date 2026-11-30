
`timescale 1ns/1ps

module tb_regfile;

reg clk;
reg rst;
reg [3:0] raddr1, raddr2, waddr;
reg [31:0] wdata;
reg we, re;

wire [31:0] rdata1, rdata2;

register_file uut (
    .clk(clk),
    .rst(rst),
    .raddr1(raddr1),
    .raddr2(raddr2),
    .waddr(waddr),
    .wdata(wdata),
    .we(we),
    .re(re),
    .rdata1(rdata1),
    .rdata2(rdata2)
);

// Clock: 10 ns period
always #5 clk = ~clk;

initial begin
    $dumpfile("regfile_test.vcd");
    $dumpvars(0, tb_regfile);

    clk = 0;
    rst = 1;
    we = 0;
    re = 0;
    waddr = 0;
    raddr1 = 0;
    raddr2 = 0;
    wdata = 0;

    // Reset registers
    #10;
    rst = 0;

    // Write 25 to x1
    @(negedge clk);
    waddr = 1;
    wdata = 25;
    we = 1;

    @(negedge clk);
    we = 0;
    re = 1;
    raddr1 = 1;

    #1;
    if (rdata1 !== 32'd25)
        $display("FAIL: x1 expected 25, got %0d", rdata1);
    else
        $display("PASS: x1 = %0d", rdata1);

    // Write 42 to x2
    @(negedge clk);
    waddr = 2;
    wdata = 42;
    we = 1;

    @(negedge clk);
    we = 0;
    raddr2 = 2;

    #1;
    if (rdata2 !== 32'd42)
        $display("FAIL: x2 expected 42, got %0d", rdata2);
    else
        $display("PASS: x2 = %0d", rdata2);

    // Verify x0 always reads zero
    raddr1 = 0;
    #1;
    if (rdata1 !== 32'd0)
        $display("FAIL: x0 must read zero");
    else
        $display("PASS: x0 = 0");

    $display("Register file test completed.");
    $finish;
end

endmodule

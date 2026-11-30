
`timescale 1ns/1ps

module tb_sha256_functions;

    reg [31:0] x;
    reg [31:0] a, b, c;
    reg [31:0] e, f, g;

    wire [31:0] big_sigma0;
    wire [31:0] big_sigma1;
    wire [31:0] small_sigma0;
    wire [31:0] small_sigma1;
    wire [31:0] ch;
    wire [31:0] maj;

    sha256_functions uut (
        .x(x),
        .a(a), .b(b), .c(c),
        .e(e), .f(f), .g(g),
        .big_sigma0(big_sigma0),
        .big_sigma1(big_sigma1),
        .small_sigma0(small_sigma0),
        .small_sigma1(small_sigma1),
        .ch(ch),
        .maj(maj)
    );

    initial begin
        $dumpfile("sha256_functions.vcd");
        $dumpvars(0, tb_sha256_functions);

        x = 32'h12345678;

        a = 32'hAAAAAAAA;
        b = 32'hCCCCCCCC;
        c = 32'hF0F0F0F0;

        e = 32'hAAAAAAAA;
        f = 32'hCCCCCCCC;
        g = 32'hF0F0F0F0;

        #10;

        $display("BIG SIGMA 0  = %h", big_sigma0);
        $display("BIG SIGMA 1  = %h", big_sigma1);
        $display("SMALL SIGMA 0= %h", small_sigma0);
        $display("SMALL SIGMA 1= %h", small_sigma1);
        $display("CHOICE       = %h", ch);
        $display("MAJORITY     = %h", maj);

        $finish;
    end

endmodule

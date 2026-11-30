
module tb_sha256_constants;

reg [5:0] index;
wire [31:0] k;

integer i;

sha256_constants uut (
    .index(index),
    .k(k)
);

initial begin
    $dumpfile("sha256_constants.vcd");
    $dumpvars(0, tb_sha256_constants);

    $display("SHA-256 CONSTANTS TEST");

    for (i = 0; i < 64; i = i + 1) begin
        index = i;
        #10;
        $display("K[%0d] = %h", i, k);
    end

    if (k !== 32'hc67178f2)
        $display("FAIL: K[63] incorrect");
    else
        $display("PASS: K[63] correct");

    $finish;
end

endmodule


`timescale 1ns/1ps

module tb_sha256_top;

    reg clk;
    reg rst;
    reg start;
    reg [511:0] block;

    wire busy;
    wire done;
    wire [255:0] digest;

    localparam [255:0] EXPECTED = {
        32'hba7816bf, 32'h8f01cfea,
        32'h414140de, 32'h5dae2223,
        32'hb00361a3, 32'h96177a9c,
        32'hb410ff61, 32'hf20015ad
    };

    sha256_top dut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .block(block),
        .busy(busy),
        .done(done),
        .digest(digest)
    );

   
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin

        rst = 1;
        start = 0;

        block = {
            32'h61626380,
            32'h00000000, 32'h00000000,
            32'h00000000, 32'h00000000,
            32'h00000000, 32'h00000000,
            32'h00000000, 32'h00000000,
            32'h00000000, 32'h00000000,
            32'h00000000, 32'h00000000,
            32'h00000000, 32'h00000000,
            32'h00000018
        };

        repeat(2) @(posedge clk);

        @(negedge clk);
        rst = 0;

        @(negedge clk);
        start = 1;

        @(negedge clk);
        start = 0;

        wait(done == 1'b1);
        #1;

    
        $display("SHA-256 TOP MODULE TEST");
  

        $display("Expected:");
        $display("%064h", EXPECTED);

        $display("Generated:");
        $display("%064h", digest);

        if (digest === EXPECTED) begin
            $display("PASS TOP MODULE VERIFIED");
        end
        else begin
            $display("FAIL DIGEST MISMATCH");
        end

       

        $finish;
    end

    initial begin
        #10000;
        $display("ERROR TIMEOUT");
        $finish;
    end

endmodule

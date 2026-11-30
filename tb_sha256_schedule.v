`timescale 1ns/1ps

module tb_sha256_schedule;

    reg         clk;
    reg         rst;
    reg         start;
    reg [511:0] block;
    reg [5:0]   word_index;

    wire        busy;
    wire        done;
    wire [31:0] w_out;

    // Instantiate DUT
    sha256_schedule dut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .block(block),
        .busy(busy),
        .done(done),
        .word_index(word_index),
        .w_out(w_out)
    );

    // 100 MHz clock (10 ns period)
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    // Reference helper functions for golden schedule generation
    function automatic [31:0] ref_rotr32(input [31:0] val, input [4:0] shift);
        begin
            ref_rotr32 = (val >> shift) | (val << (32 - shift));
        end
    endfunction

    function automatic [31:0] ref_sigma0(input [31:0] x);
        begin
            ref_sigma0 = ref_rotr32(x, 7) ^ ref_rotr32(x, 18) ^ (x >> 3);
        end
    endfunction

    function automatic [31:0] ref_sigma1(input [31:0] x);
        begin
            ref_sigma1 = ref_rotr32(x, 17) ^ ref_rotr32(x, 19) ^ (x >> 10);
        end
    endfunction

    reg [31:0] expected_w [0:63];
    integer idx;
    integer errors;

    task automatic compute_golden_schedule(input [511:0] msg_block);
        integer k;
        begin
            for (k = 0; k < 16; k = k + 1) begin
                expected_w[k] = msg_block[511 - k*32 -: 32];
            end
            for (k = 16; k < 64; k = k + 1) begin
                expected_w[k] = expected_w[k-16]
                              + ref_sigma0(expected_w[k-15])
                              + expected_w[k-7]
                              + ref_sigma1(expected_w[k-2]);
            end
        end
    endtask

    initial begin
        errors     = 0;
        rst        = 1'b1;
        start      = 1'b0;
        block      = 512'd0;
        word_index = 6'd0;

        // Standard FIPS 180-4 padded block for "abc"
        // "abc" = 0x616263, followed by 0x80, zero padding, and 24-bit length (0x18) at end
        block = {
            32'h61626380, 32'h00000000, 32'h00000000, 32'h00000000,
            32'h00000000, 32'h00000000, 32'h00000000, 32'h00000000,
            32'h00000000, 32'h00000000, 32'h00000000, 32'h00000000,
            32'h00000000, 32'h00000000, 32'h00000000, 32'h00000018
        };

        compute_golden_schedule(block);

        // Hold reset for two clock edges
        repeat (2) @(posedge clk);
        @(negedge clk);
        rst = 1'b0;

        // Verify initial idle state
        @(posedge clk);
        #1;
        if (busy !== 1'b0 || done !== 1'b0) begin
            $display("ERROR: Expected busy=0 and done=0 after reset at t=%0t", $time);
            errors = errors + 1;
        end

        // Pulse start for one cycle
        @(negedge clk);
        start = 1'b1;
        @(posedge clk);
        @(negedge clk);
        start = 1'b0;

        // Wait until done is asserted
        wait (done === 1'b1);
        #1;
        if (busy !== 1'b0) begin
            $display("ERROR: Expected busy=0 when done=1 at t=%0t", $time);
            errors = errors + 1;
        end

        // Check all 64 expanded words via word_index and w_out
        for (idx = 0; idx < 64; idx = idx + 1) begin
            word_index = idx[5:0];
            #1;
            if (w_out !== expected_w[idx]) begin
                $display("ERROR at W[%0d]: got 0x%08h, expected 0x%08h",
                         idx, w_out, expected_w[idx]);
                errors = errors + 1;
            end
        end

        // Verify done clears after returning to IDLE
        @(posedge clk);
        #1;
        if (done !== 1'b0) begin
            $display("ERROR: Expected done to deassert after DONE cycle at t=%0t", $time);
            errors = errors + 1;
        end

        if (errors == 0) begin
            $display("PASS: All 64 SHA-256 schedule words and control signals matched.");
        end else begin
            $display("FAIL: Encountered %0d error(s).", errors);
        end

        $finish;
    end

endmodule
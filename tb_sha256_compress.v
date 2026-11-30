`timescale 1ps/1ps
module tb_sha256_copress;
reg clk;
reg rst;

reg schedule_start;
reg compress_start;
 reg[511:0] message_block;

wire schedule_busy;
wire schedule_done;
wire compress_busy;
wire compress_done;

wire[5:0] word_index;
wire[31:0]w_out;
wire[255:0]digest;

integer errors;
localparam [255:0] EXPECTED_DIGEST= {
    32'hba7816bf,
    32'h8f01cfea,
    32'h414140de,
    32'h5dae2223,
    32'hb00361a3,
    32'h96177a9c,
    32'hb410ff61,
    32'hf20015ad
};

sha256_schedule schedule_unit(
    .clk(clk),
    .rst(rst),
    .start(schedule_start),
    .block(message_block),
    .busy(schduale_busy),
    .done(schduale_done),
    .word_index(word_index),
    .w_out(w_out)
);

sha256_compress compress_unit(
    .clk(clk),
    .rst(rst),
    .start(compress_start),
    .w_in(w_out),
    .word_index(word_index),
    .busy(compress_busy),
    .done(compress_done),
    digest(digest) 
);

initial begin
    clk = 0;
    forever #5 clk=~clk;
end

initial begin
    error = 0;

    rst = 1;
    schedule_start = 0;
    compress_start = 0;
    message_block = {
    32'h61626380,
    32'h00000000,
    32'h00000000,

    }
end
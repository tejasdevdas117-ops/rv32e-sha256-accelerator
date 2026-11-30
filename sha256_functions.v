
module sha256_functions (
    input  wire [31:0] x,

    input  wire [31:0] a,
    input  wire [31:0] b,
    input  wire [31:0] c,

    input  wire [31:0] e,
    input  wire [31:0] f,
    input  wire [31:0] g,

    output wire [31:0] big_sigma0,
    output wire [31:0] big_sigma1,

    output wire [31:0] small_sigma0,
    output wire [31:0] small_sigma1,

    output wire [31:0] ch,
    output wire [31:0] maj
);

    // Big Sigma 0
    assign big_sigma0 =
        {x[1:0], x[31:2]} ^
        {x[12:0], x[31:13]} ^
        {x[21:0], x[31:22]};

    // Big Sigma 1
    assign big_sigma1 =
        {x[5:0], x[31:6]} ^
        {x[10:0], x[31:11]} ^
        {x[24:0], x[31:25]};

    // Small Sigma 0
    assign small_sigma0 =
        {x[6:0], x[31:7]} ^
        {x[17:0], x[31:18]} ^
        (x >> 3);

    // Small Sigma 1
    assign small_sigma1 =
        {x[16:0], x[31:17]} ^
        {x[18:0], x[31:19]} ^
        (x >> 10);

    // Choice function
    assign ch = (e & f) ^ (~e & g);

    // Majority function
    assign maj = (a & b) ^ (a & c) ^ (b & c);

endmodule


module ram_32 (
    input wire clk,
    input wire wr_en,
    input wire [4:0] wadd,
    input wire [31:0] din,

    input wire rd_en,
    output reg [31:0] dout,
    input wire [4:0] radd
);

    reg [31:0] mem [0:31];

    always @(posedge clk) begin
        if (wr_en) begin
            mem[wadd] <= din;
        end

        if (rd_en) begin
            dout <= mem[radd];
        end
    end

endmodule

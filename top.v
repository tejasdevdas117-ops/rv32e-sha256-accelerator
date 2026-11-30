
module sha256_top (
    input clk,
    input rst,
    input start,
    input [511:0] block,

    output reg busy,
    output reg done,
    output [255:0] digest
);

    localparam IDLE           = 2'b00;
    localparam WAIT_SCHEDULE  = 2'b01;
    localparam WAIT_COMPRESS  = 2'b10;

    reg [1:0] state;

    reg schedule_start;
    reg compress_start;

    wire schedule_busy;
    wire schedule_done;

    wire compress_busy;
    wire compress_done;

    wire [5:0] word_index;
    wire [31:0] w_out;

   
    sha256_schedule schedule_unit (
        .clk(clk),
        .rst(rst),
        .start(schedule_start),
        .block(block),
        .busy(schedule_busy),
        .done(schedule_done),
        .word_index(word_index),
        .w_out(w_out)
    );

  
    sha256_compress compress_unit (
        .clk(clk),
        .rst(rst),
        .start(compress_start),
        .w_in(w_out),
        .word_index(word_index),
        .busy(compress_busy),
        .done(compress_done),
        .digest(digest)
    );

    // Main controller
    always @(posedge clk or posedge rst) begin

        if (rst) begin
            state <= IDLE;

            schedule_start <= 0;
            compress_start <= 0;

            busy <= 0;
            done <= 0;
        end

        else begin

          
            schedule_start <= 0;
            compress_start <= 0;
            done <= 0;

            case (state)

                IDLE: begin
                    busy <= 0;

                    if (start) begin
                        busy <= 1;
                        schedule_start <= 1;
                        state <= WAIT_SCHEDULE;
                    end
                end

                WAIT_SCHEDULE: begin

                    if (schedule_done) begin
                        compress_start <= 1;
                        state <= WAIT_COMPRESS;
                    end

                end

                WAIT_COMPRESS: begin

                    if (compress_done) begin
                        busy <= 0;
                        done <= 1;
                        state <= IDLE;
                    end

                end

                default: begin
                    state <= IDLE;
                    busy <= 0;
                end

            endcase
        end
    end

endmodule

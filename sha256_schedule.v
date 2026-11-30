module sha256_schedule (
    input clk,
    input rst,
    input start,
    input [511:0] block,

    output reg busy,
    output reg done,

    input [5:0] word_index,
    output reg [31:0] w_out
);

    reg [1:0] state, next_state;
    reg [31:0] w [0:63];
    reg [5:0] t;
    integer i; 

    localparam IDLE   = 2'b00;
    localparam LOAD   = 2'b01;
    localparam EXPAND = 2'b10;
    localparam DONE   = 2'b11;

  
    function [31:0] rotr32;
        input [31:0] val;
        input [4:0]  shift;
        begin
            rotr32 = (val >> shift) | (val << (32 - shift));
        end
    endfunction

    function [31:0] sigma0;
        input [31:0] x;
        begin
            sigma0 = rotr32(x, 7) ^ rotr32(x, 18) ^ (x >> 3);
        end
    endfunction

    function [31:0] sigma1;
        input [31:0] x;
        begin
            sigma1 = rotr32(x, 17) ^ rotr32(x, 19) ^ (x >> 10);
        end
    endfunction

  
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= IDLE;
        end else begin
            state <= next_state;
        end
    end

   
    always @(*) begin
        case (state)
            IDLE: begin 
                if (start) 
                    next_state = LOAD;
                else
                    next_state = IDLE;
            end

            LOAD: begin
                next_state = EXPAND;
            end

            EXPAND: begin
                if (t == 6'd63)
                    next_state = DONE;
                else
                    next_state = EXPAND;
            end

            DONE: begin
                next_state = IDLE;
            end

            default: begin
                next_state = IDLE;
            end
        endcase
    end

   
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            busy <= 1'b0;
            done <= 1'b0;
            t    <= 6'd0;
        end else begin
            case (state)
                IDLE: begin
                    busy <= 1'b0;
                    done <= 1'b0;
                    if (start) begin
                        busy <= 1'b1;
                    end
                end

                LOAD: begin
                    busy <= 1'b1;
                    done <= 1'b0;
                    for (i = 0; i < 16; i = i + 1) begin
                        w[i] <= block[511 - i*32 -: 32];
                    end
                    t <= 6'd16;
                end

                EXPAND: begin
                    w[t] <= w[t-16] + sigma0(w[t-15]) + w[t-7] + sigma1(w[t-2]);
                    if (t < 63) begin
                        t <= t + 1;
                    end
                end

                DONE: begin
                    busy <= 1'b0;
                    done <= 1'b1;
                end
            endcase
        end
    end

   
    always @(*) begin
        w_out = w[word_index];
    end

endmodule
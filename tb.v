```verilog
`timescale 1ns/1ps

module tb;

reg [3:0] a;
reg [3:0] b;
reg [2:0] op;
wire [3:0] result;
$files = Get-ChildItem -File -Filter *.v | Where-Object { $_.Name -ne "tb.v" } | ForEach-Object { $_.FullName }

iverilog -g2012 -s tb_rv32e_cpu -o cpu_sim $files
// Instantiate the ALU
alu uut   (
    .a(a),
    .b(b),
    .op(op),
    .result(result)
);

// Generate waveform file
initial begin
    $dumpfile("alu.vcd");
    $dumpvars(0, tb);
end

// Apply test cases
initial begin
    $monitor("Time=%0t | OP=%b | A=%b | B=%b | Result=%b",
             $time, op, a, b, result);

    op = 3'b000;
    a = 4'b0100;
    b = 4'b0001;
    #10;

    op = 3'b001;
    a = 4'b1010;
    b = 4'b0101;
    #10;

    op = 3'b010;
    a = 4'b1111;
    b = 4'b0101;
    #10;

    op = 3'b011;
    a = 4'b1010;
    b = 4'b0101;
    #10;

    op = 3'b100;
    a = 4'b1111;
    b = 4'b1111;
    #10;

    $finish;
end

endmodule
```
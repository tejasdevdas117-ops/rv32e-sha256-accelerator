
`timescale 1ns/1ps

module tb_imm_gen;

reg  [31:0] instruction;
wire [31:0] imm;

imm_gen uut (
    .instruction(instruction),
    .imm(imm)
);

initial begin
    $dumpfile("imm_gen.vcd");
    $dumpvars(0, tb_imm_gen);

    // ADDI x1, x0, 5
    instruction = 32'h00500093;
    #10;
    $display("ADDI: instruction=%h imm=%h", instruction, imm);
    if (imm !== 32'd5) $fatal(1, "ADDI immediate failed");

    // ADDI x1, x0, -1
    instruction = 32'hFFF00093;
    #10;
    $display("Negative ADDI: imm=%h", imm);
    if (imm !== 32'hFFFFFFFF) $fatal(1, "Sign extension failed");

    // SW x2, 8(x1)
    instruction = 32'h0020A423;
    #10;
    $display("SW: imm=%h", imm);
    if (imm !== 32'd8) $fatal(1, "S-type immediate failed");

    $display("All immediate-generator tests passed.");
    $finish;
end

endmodule

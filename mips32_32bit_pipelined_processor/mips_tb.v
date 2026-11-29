`timescale 1ns / 1ps
// Straight-line test: R4 = 10 + 20, R5 = R4 + 25.
// No forwarding in hardware, so dummy instructions separate dependent ones.
module test_mips32;

  reg clk1, clk2;
  integer k, errors;

  MIPS mips (clk1, clk2);

  // Two-phase non-overlapping clock
  initial begin
    clk1 = 0; clk2 = 0;
    repeat (20) begin
      #5 clk1 = 1;  #5 clk1 = 0;
      #5 clk2 = 1;  #5 clk2 = 0;
    end
  end

  initial begin
    for (k = 0; k < 32; k = k + 1)
      mips.Reg[k] = k;

    mips.Mem[0] = 32'h2801000a; // ADDI R1, R0, 10
    mips.Mem[1] = 32'h28020014; // ADDI R2, R0, 20
    mips.Mem[2] = 32'h28030019; // ADDI R3, R0, 25
    mips.Mem[3] = 32'h0ce77800; // OR R7, R7, R7 -- dummy instruction
    mips.Mem[4] = 32'h0ce77800; // OR R7, R7, R7 -- dummy instruction
    mips.Mem[5] = 32'h00222000; // ADD R4, R1, R2
    mips.Mem[6] = 32'h0ce77800; // OR R7, R7, R7 -- dummy instruction
    mips.Mem[7] = 32'h00832800; // ADD R5, R4, R3
    mips.Mem[8] = 32'hfc000000; // HLT

    mips.HALTED = 0;
    mips.PC = 0;
    mips.BRANCH_TAKEN = 0;
  end

  initial begin
    $dumpfile("mips.vcd");
    $dumpvars(0, test_mips32);
    #280
    for (k = 0; k < 6; k = k + 1)
      $display("R%1d - %2d", k, mips.Reg[k]);
    errors = 0;
    if (mips.Reg[1] !== 10) errors = errors + 1;
    if (mips.Reg[2] !== 20) errors = errors + 1;
    if (mips.Reg[3] !== 25) errors = errors + 1;
    if (mips.Reg[4] !== 30) errors = errors + 1;
    if (mips.Reg[5] !== 55) errors = errors + 1;
    if (mips.HALTED !== 1)  errors = errors + 1;
    if (errors == 0) $display("PASS");
    else             $display("FAIL (%0d errors)", errors);
    $finish;
  end

endmodule

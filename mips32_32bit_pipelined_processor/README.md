# 5-Stage Pipelined MIPS32 Processor  
**Built using Verilog | RTL-based CPU Design | NPTEL Guided Project**

## Overview

This project is a custom-designed 32-bit **5-stage pipelined MIPS32 processor**, developed as part of the NPTEL course *Hardware Modeling using Verilog* by **Prof. Indranil Sengupta**. It supports a 14-instruction MIPS-style subset and resolves branches in hardware with wrong-path squashing.

The processor simulates instruction execution through five stages:  
**IF → ID → EX → MEM → WB**, driven by a two-phase non-overlapping clock (`clk1`: IF, EX, WB; `clk2`: ID, MEM).

---

## Instruction Format

The MIPS32 instruction set architecture supports three types of instructions:

![Instruction Formats](quick.png)

- **R-type**: Used for register-to-register ALU operations
- **I-type**: Used for immediate operations, memory access, and branches
- **J-type**: Used for jump instructions (not included in this processor)

---

## Key Features

- Fully functional **32-bit pipelined CPU** in Verilog
- Supports 14 custom MIPS-style instructions (R-type, I-type, load/store, branch, halt)
- Branches resolved in the **EX stage**; the wrong-path instruction is **squashed** by gating its memory and register writes
- Single unified memory (1K x 32-bit words, 4 KB) shared by instructions and data
- Two-phase clocking system to separate pipeline stages
- Self-checking testbenches for straight-line code and a branch loop (factorial)

---

## Architecture and Data Flow

The processor follows the classic 5-stage pipeline and manages instruction/control flow through a datapath consisting of the following elements:

![Processor Datapath](flow.png)

### Pipelined Stages

1. **IF (Instruction Fetch)**  
   Fetches instruction from memory and calculates next PC.

2. **ID (Instruction Decode & Register Fetch)**  
   Decodes opcode, reads registers, and performs sign extension for immediate values.

3. **EX (Execution/Address Calculation)**  
   Executes ALU operations or computes branch target addresses.

4. **MEM (Memory Access)**  
   Loads data from memory or writes to memory.

5. **WB (Write Back)**  
   Writes result back to register file.

---

## Instruction Set

| Opcode   | Instruction     | Type     | Description                             |
|----------|------------------|----------|-----------------------------------------|
| `000000` | ADD              | RR-ALU   | Register-register addition              |
| `000001` | SUB              | RR-ALU   | Register-register subtraction           |
| `000010` | AND              | RR-ALU   | Bitwise AND                             |
| `000011` | OR               | RR-ALU   | Bitwise OR                              |
| `000100` | SLT              | RR-ALU   | Set less than                           |
| `000101` | MUL              | RR-ALU   | Multiplication                          |
| `001000` | LW               | LOAD     | Load word from memory                   |
| `001001` | SW               | STORE    | Store word to memory                    |
| `001010` | ADDI             | RM-ALU   | Add immediate                           |
| `001011` | SUBI             | RM-ALU   | Subtract immediate                      |
| `001100` | SLTI             | RM-ALU   | Set less than immediate                 |
| `001101` | BNEQZ            | BRANCH   | Branch if not equal to zero             |
| `001110` | BEQZ             | BRANCH   | Branch if equal to zero                 |
| `111111` | HLT              | HALT     | Halt the processor                      |

---

## Clock Cycle Execution

The pipelined design allows multiple instructions to be in different stages of execution simultaneously. Below is a visual representation:

![Pipeline Clock Cycle](clockcycles.png)

Each instruction progresses one stage per clock cycle, and the pipeline is kept busy with new instructions entering every cycle.

---

## Hazard Handling

- **Data Hazards (software)**  
  There is no forwarding or stall logic. Dependent instructions must be separated by independent or dummy instructions (e.g. `OR R7, R7, R7`), as done in the testbenches.

- **Control Hazards (hardware)**  
  Branch conditions are evaluated in the **EX stage**. On a taken branch, IF fetches the target and sets `BRANCH_TAKEN`; the one instruction already fetched after the branch is **squashed** by blocking its memory write (MEM) and register write (WB). The flag clears on the next normal fetch. A branch on the wrong path is ignored.

- **Structural Hazards**  
  Instructions and data share one memory. IF reads it on `clk1` and MEM accesses it on `clk2`, so the two-phase clock keeps the accesses apart. The register file is read in ID (`clk2`) and written in WB (`clk1`).

---

## Design Decisions

- Inter-stage pipeline registers (e.g., `IF_ID_IR`, `ID_EX_A`) store intermediate values and control signals.
- Memory is modeled as a 1K-word array of 32-bit words (`Mem[1023:0]`, 4 KB), word-addressed.
- `R0` reads as zero.
- Register file consists of 32 general-purpose registers (`Reg[31:0]`).
- Custom `TYPE` control values distinguish instruction categories in pipeline stages.

---

## Technologies Used

- **Verilog HDL**
- **RTL Design Methodology**
- **Digital Logic and Computer Architecture**
- Simulated using **ModelSim**, **Vivado**, or other compatible tools

---

## Project Highlights

- Built a functional pipelined processor with support for branching, arithmetic, and memory operations
- Gained practical exposure to instruction-level parallelism and pipeline design
- Implemented branch resolution with wrong-path squashing
- Reinforced key concepts of datapath design and control signal management

---

## How to Run

Two self-checking testbenches are included. With Icarus Verilog:

```bash
iverilog -o mips_tb MIPS.v mips_tb.v && vvp mips_tb                 # R4 = 30, R5 = 55 -> PASS
iverilog -o mips_branch_tb MIPS.v mips_branch_tb.v && vvp mips_branch_tb   # 5! = 120 -> PASS
```

- `mips_tb.v`: straight-line ADDI/ADD program, checks R1-R5 and HALT.
- `mips_branch_tb.v`: factorial of `Mem[200]` with a `BNEQZ` loop; checks the result stored to `Mem[198]` and that the CPU halts.

Both also write a VCD file for viewing pipeline registers (`IF_ID_IR`, `ID_EX_A`, ...) in a waveform viewer.



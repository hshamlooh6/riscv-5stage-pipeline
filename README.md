# 5-Stage Pipelined 64-bit RISC-V Processor (VHDL)

[![Simulate](https://github.com/OWNER/REPO/actions/workflows/simulate.yml/badge.svg)](https://github.com/OWNER/REPO/actions/workflows/simulate.yml)

A 64-bit RISC-V processor with a classic 5-stage pipeline (IF, ID, EX, MEM, WB), written in VHDL.
Built as the course project for **Computer Architecture I (ITCE 364)** at the University of Bahrain.

The design follows the pipelined datapath from Patterson & Hennessy, *Computer Organization and Design RISC-V Edition*, Chapter 4.
It is pipelined **without hazard handling** (project option 2): data and control hazards are avoided by placing NOPs in the program.

## Features

- 64-bit registers and datapath, 32-bit instructions
- 5 pipeline stages with 4 pipeline registers (IF/ID, ID/EX, EX/MEM, MEM/WB)
- 32 × 64-bit register file (x0 is always 0)
- Instruction memory (ROM) holding a 20-instruction test program
- Data memory: 32 × 64-bit words (256 bytes), with 64-bit and 32-bit access
- Branch decision in the MEM stage: `PCSrc = Branch AND branch_flag`
- 13 supported instructions:

| Type | Required | Bonus |
|---|---|---|
| R-type (ALU) | `add`, `sub`, `and`, `or` | `xor` |
| I-type | `ld` | `addi`, `lw` |
| S-type | `sd` | `sw` |
| SB-type (branch) | `beq` | `bne`, `blt` |

## Control signals

The control unit produces three groups of signals that travel down the pipeline with each instruction:

| Group | Bits | Used in |
|---|---|---|
| `WB` | `RegWrite & MemtoReg` | Write Back |
| `M` | `WordAccess & Branch & MemRead & MemWrite` | Memory |
| `EX` | `ALUSrc & ALUOp(1:0)` | Execute |

`WordAccess` is an extra bit added for the 32-bit `lw` / `sw` instructions.

## Repository structure

```
src/
  processor.vhd            Top level: connects all stages and pipeline registers
  IF_stage.vhd             PC register, PC + 4, branch mux
  instruction_memory.vhd   ROM with the test program
  IF_ID.vhd                IF/ID pipeline register
  ID.vhd                   Decode stage (register file, control unit, immediate generator)
  control_unit.vhd         Main control unit
  regfile_64_bit.vhd       32 x 64-bit register file
  imm_gen.vhd              Immediate generator (I, S and SB formats)
  ID_EX.vhd                ID/EX pipeline register
  EX.vhd                   Execute stage (ALU, ALUSrc mux, branch target, branch_flag)
  alu_control.vhd          ALU control
  alu_64_bit.vhd           64-bit ALU
  EX_MEM.vhd               EX/MEM pipeline register
  MEM.vhd                  Memory stage (data memory, PCSrc)
  data_memory.vhd          Data memory with 64-bit and 32-bit access
  MEM_WB.vhd               MEM/WB pipeline register
  WB.vhd                   Write Back stage (MemtoReg mux)
tb/
  processor_tb.vhd         Self-checking testbench
.github/workflows/
  simulate.yml             CI: runs the testbench on every push and pull request
Makefile                   Compile and run the testbench with GHDL
docs/
  Project_ITCE_364_Report.pdf    Full project report
  Project_ITCE_364_Report.docx   Full project report (Word)
```

## Test program

The program is stored in `instruction_memory.vhd`. NOPs are placed after instructions whose result is needed next, because the design has no forwarding.

| PC | Instruction | Result |
|---|---|---|
| 0 | `addi x1, x0, 10` | x1 = 10 |
| 4–12 | 3 × NOP | wait for x1 |
| 16 | `add x2, x1, x1` | x2 = 20 |
| 20–28 | 3 × NOP | wait for x2 |
| 32 | `sub x3, x1, x2` | x3 = −10 |
| 36 | `and x4, x1, x2` | x4 = 0 |
| 40 | `or x5, x1, x2` | x5 = 30 |
| 44 | `xor x6, x1, x2` | x6 = 30 |
| 48 | `beq x1, x1, +20` | taken, jumps to PC 68 |
| 52 | `sd x2, 0(x0)` | Mem[0] = 20 |
| 56 | `ld x7, 0(x0)` | x7 = 20 |
| 60 | `sw x3, 8(x0)` | Mem[8] (low word) = −10 |
| 64 | NOP | skipped by the branch |
| 68 | `lw x8, 8(x0)` | x8 = −10 |
| 72 | `bne x1, x2, +40` | taken |
| 76 | `blt x3, x1, +48` | taken |

Because the branch is decided in the MEM stage and there is no flushing, the three instructions after `beq` (`sd`, `ld`, `sw`) still run. The NOP at PC 64 is the one skipped by the jump.

## Simulation

The design works in Quartus with ModelSim / Questa, and it also runs in the open-source simulator [GHDL](https://github.com/ghdl/ghdl).

**Quartus:** add all files from `src/` to a project, set `processor` as the top-level entity, and simulate it with a clock and a short reset pulse at the start.

**GHDL:** from the repository root, run:

```sh
make
```

This compiles `src/` and `tb/` in dependency order with `--std=08` and runs the self-checking testbench (see [Verification](#verification)). `make clean` removes the build files.

The debug outputs `debug_pc`, `debug_wb_rd`, `debug_wb_data` and `debug_wr_en` show every register write.

### Expected register writes

| Register | Value |
|---|---|
| x1 | 10 |
| x2 | 20 |
| x3 | −10 |
| x4 | 0 |
| x5 | 30 |
| x6 | 30 |
| x7 | 20 |
| x8 | −10 |

## Verification

`tb/processor_tb.vhd` is a self-checking VHDL-2008 testbench. It drives a 10 ns clock and a short reset pulse, runs the program in `instruction_memory.vhd`, and records every register write from the processor's debug outputs. It checks:

- **Registers:** x1 to x8 hold the expected values above (all 64 bits, with −10 as `0xFFFFFFFFFFFFFFF6`), and each one is written exactly once.
- **No stray writes:** x0 and x9 to x31 are never written.
- **Branch:** `beq` is taken, so the PC goes from 60 straight to 68, and the NOP at PC 64 is never fetched.

The testbench prints a `PASS` or `FAIL` line for each check and a summary. If any check fails, it stops with an assertion failure, so the run exits with an error.

**Run it locally** (needs [GHDL](https://github.com/ghdl/ghdl) and `make`):

```sh
make
```

A passing run ends with:

```
---- Summary ----
12 passed, 0 failed
RESULT: PASS
```

**Continuous integration:** `.github/workflows/simulate.yml` installs GHDL on `ubuntu-latest` and runs `make sim` on every push and pull request. The job fails if the testbench fails. The badge at the top of this page shows the latest result.

## Team

| Name | What they built |
|---|---|
| Ali Ismaeel | TODO |
| Mohmood Abdulghani | TODO |
| Hussain Ali Merza Shamlooh | TODO |

Instructor: Dr. Jalal Khlaifat, Department of Computer Engineering, College of Information Technology, University of Bahrain.

# RV32I 5-Stage Pipelined CPU: Spec v0.1

Date: 7 Dec 2026
Status: draft, edit as decisions change

## 1. Goal
A single-core, in-order, 32-bit RISC-V processor that runs RV32I code correctly, is verified against a Python reference model, and goes through synthesis, physical design and DFT later. Correctness and measured results matter more than features.

## 2. ISA
- RV32I base integer subset, 37 instructions (opcode table in `spec/opcodes.md`, checked against the RISC-V manual, Volume I, chapter 36).
- In scope: LUI, AUIPC, JAL, JALR, BEQ/BNE/BLT/BGE/BLTU/BGEU, LB/LH/LW/LBU/LHU, SB/SH/SW, ADDI/SLTI/SLTIU/XORI/ORI/ANDI, SLLI/SRLI/SRAI, ADD/SUB/SLL/SLT/SLTU/XOR/SRL/SRA/OR/AND.
- Out of scope for v1: FENCE, ECALL, EBREAK, CSRs, interrupts, M extension, compressed instructions.
- HINT encodings (rd = x0) run as no-ops because writes to x0 are ignored.
- Build order inside the subset: LW and SW first, then LB/LH/LBU/LHU/SB/SH.

## 3. Pipeline

| Stage | Work |
|---|---|
| IF | Send PC to instruction memory, compute PC+4, select next PC |
| ID | Decode, read the register file, generate the immediate, detect load-use hazards |
| EX | ALU operation, branch comparison and target, forwarding muxes |
| MEM | Data memory read or write, byte enables |
| WB | Select ALU result, load data or PC+4, write the register file |

## 4. Hazard handling
- Forwarding from EX/MEM and MEM/WB into the EX stage operands.
- Load-use: stall 1 cycle (hold IF and ID, insert a bubble into EX).
- Branches and jumps: resolved in EX. Predict not-taken. A taken branch, JAL or JALR flushes IF and ID (2-cycle penalty).
- Register file write-through: a read in ID in the same cycle as a write to the same register returns the new value.
- x0 always reads as zero and ignores writes.

## 5. Memory
- Harvard architecture: separate instruction and data memories, no cache.
- Size 4 KB each (1K words), depth is a parameter. Use 256 words for the physical design run unless an SRAM macro is available.
- Synchronous read, one-cycle access, no wait states in v1.
- Instruction port: `imem_addr[31:0]`, `imem_rdata[31:0]`.
- Data port: `dmem_addr[31:0]`, `dmem_wdata[31:0]`, `dmem_we`, `dmem_be[3:0]`, `dmem_rdata[31:0]`.
- Misaligned accesses are not supported in v1 (tests must not generate them).

## 6. Reset and clock
- One clock, synchronous active-high reset.
- PC resets to 0x0000_0000.

## 7. Performance counters
Cycles, retired instructions, load-use stall cycles, branch flush cycles. CPI = cycles / retired.

## 8. Verification plan
1. Unit testbenches with random tests for the register file, ALU, immediate generator and decoder.
2. A Python instruction-set simulator as the golden model. Compare register and memory state after each program.
3. Directed tests for every instruction, forwarding path, load-use stall and taken/not-taken branch.
4. riscv-tests and small compiled programs (sorting, Fibonacci).
5. One command runs the whole regression and prints pass/fail.

## 9. Results to measure (not targets)
- CPI on the test programs.
- Fmax and area from synthesis.
- Later: timing closure, utilization and DRC/LVS from physical design, fault coverage from DFT.

## 10. Later extensions
1. Dynamic branch predictor (project 53).
2. Unified memory with an arbiter, and the CPI penalty against Harvard.
3. Single L1 data cache with write-back (project 57).
4. FPGA demo on the Intel board.

## 11. Open decisions
- Memory modelled as flops or an SRAM macro for physical design.
- Whether LB/LH/SB/SH land in week 1 or week 2.

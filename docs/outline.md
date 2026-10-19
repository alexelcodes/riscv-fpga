# Thesis outline (draft)

**How to use**
- **Covers** — what the section is about; use it to decide where a note belongs.
- **Notes** — short bullet points: facts, decisions (with reason), results, problems, sources. Add date where relevant.
- Not sure where a note belongs → **Inbox**, sort later.
- New source → add to **References**, cite it in notes as `[Author Year]`.
- New abbreviation → add to **Abbreviations**.

Template rules: max 3 heading levels (1, 1.1, 1.1.1); no single subchapter (2.1 requires 2.2).

---

## Inbox

- 

---

## 1 Introduction

**Covers**
- Topic and motivation — why custom processors and RISC-V are relevant
- Previous work and gap — what others have done, what this thesis does differently
- Objective and research questions
- Scope and limitations — what is included and excluded
- Thesis structure — one line per chapter (written last)

**Notes**
- Scope: single-cycle (non-pipelined) core, RV32I subset, FPGA only (no ASIC flow)

## 2 Theoretical background

**Covers**
- CPU basics, ISA, RISC vs CISC
- RISC-V and RV32I
- Single-cycle microarchitecture
- VHDL, simulation, FPGA (PYNQ-Z2)
- Verification: testbench, self-checking, reference model

**Notes**
- 

## 3 Requirements and tools

**Covers**
- Requirements (MoSCoW: must / should / could / won't have)
- Tools and versions: VHDL, GHDL, Vivado, RISC-V GCC
- Hardware: PYNQ-Z2, display

**Notes**
- Simulation on macOS (Apple Silicon): GHDL 6.0.0 (LLVM backend), Surfer 0.7.0 waveform viewer (2026-10-04)

## 4 Design and implementation

**Covers**
- Core architecture, block diagram
- Modules: ALU, register file, immediate generator, decoder/control, PC, memory
- Design decisions and alternatives considered
- FPGA integration: constraints, clock, I/O, display

**Notes**
- ALU v1: 32-bit, add/sub only, combinational, `rtl/alu.vhd` (2026-10-05)
- ALU v2: all 10 RV32I operations (ADD, SUB, AND, OR, XOR, SLL, SRL, SRA, SLT, SLTU); op codes = {funct7(5), funct3} to simplify decoding; shift amount = lower 5 bits of b (2026-10-19)

## 5 Verification

**Covers**
- Verification strategy
- Unit testbenches per module
- Test programs and comparison with reference
- Bugs found and how they were fixed

**Notes**
- ALU testbench: self-checking (assert + report), 6 vectors incl. negative numbers, all pass; waveform checked in Surfer (2026-10-05)
- ALU v2 testbench: 18 vectors incl. edge cases (overflow wrap, shift by >31, signed vs unsigned compare), error counter + PASSED/FAILED summary; all pass (2026-10-19)

## 6 Results

**Covers**
- Implemented instructions
- Test results (passed / failed)
- Resource usage (LUT, FF, BRAM), Fmax
- Hardware demo

**Notes**
- 

## 7 Discussion

**Covers**
- Results vs objectives and research questions
- Comparison with previous work
- Problems and limitations

**Notes**
- 

## 8 Conclusion

**Covers**
- Objective, what was done, main findings
- Evaluation of the work
- How the results can be used
- Future work

**Notes**
- 

---

## References

Format: Author. Year. Title. Publisher / URL. Accessed date (for web sources).

- 

## Abbreviations

- 

## Appendices (optional)

- 

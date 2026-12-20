# riscv-fpga

Single-cycle RISC-V (RV32I) processor written in VHDL, targeting the PYNQ-Z2 FPGA board (Zynq-7020).

## Status

Work in progress.

- [x] [ALU](rtl/alu.vhd): all RV32I arithmetic, logic, shift, and compare operations
- [x] [Register file](rtl/regfile.vhd): 32 × 32-bit, two read ports, one write port, x0 hard-wired to zero
- [ ] Program counter and next-PC logic
- [ ] Instruction decoder and immediate generator
- [ ] Instruction and data memory
- [ ] Top-level single-cycle core
- [ ] Synthesis and test on PYNQ-Z2

Each module has a self-checking testbench that prints OK/FAIL for every check.

## Structure

```
rtl/   VHDL source
tb/    testbenches
```

## Tools

- GHDL 6.0 (VHDL-2008) for simulation
- Surfer for waveforms
- Vivado for synthesis

## Running a testbench

```sh
mkdir -p build
ghdl -a --std=08 --workdir=build rtl/alu_pkg.vhd rtl/alu.vhd rtl/regfile.vhd tb/alu_tb.vhd tb/regfile_tb.vhd

# ALU
ghdl -e --std=08 --workdir=build -o build/alu_tb alu_tb
./build/alu_tb --wave=build/alu_tb.ghw
surfer build/alu_tb.ghw

# Register file
ghdl -e --std=08 --workdir=build -o build/regfile_tb regfile_tb
./build/regfile_tb --wave=build/regfile_tb.ghw
surfer build/regfile_tb.ghw
```

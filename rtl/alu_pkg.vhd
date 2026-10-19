library ieee;
use ieee.std_logic_1164.all;

package alu_pkg is
  -- ALU operation codes: {funct7(5), funct3} of the RISC-V instruction
  subtype alu_op_t is std_logic_vector(3 downto 0);

  constant ALU_ADD  : alu_op_t := "0000";
  constant ALU_SUB  : alu_op_t := "1000";
  constant ALU_SLL  : alu_op_t := "0001";
  constant ALU_SLT  : alu_op_t := "0010";
  constant ALU_SLTU : alu_op_t := "0011";
  constant ALU_XOR  : alu_op_t := "0100";
  constant ALU_SRL  : alu_op_t := "0101";
  constant ALU_SRA  : alu_op_t := "1101";
  constant ALU_OR   : alu_op_t := "0110";
  constant ALU_AND  : alu_op_t := "0111";
end package alu_pkg;
